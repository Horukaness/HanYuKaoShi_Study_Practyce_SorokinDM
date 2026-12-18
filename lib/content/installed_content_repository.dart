import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../accounts/api_client.dart';
import '../characters/study_character.dart';
import '../dictionary/local_word_repository.dart';
import '../dictionary/word.dart';
import '../dictionary/word_repository.dart';
import '../storage/app_database.dart';
import '../storage/progress_tables.dart';
import 'content_download_repository.dart';
import 'content_version.dart';
import 'installed_catalog.dart';

class InstalledContentRepository extends ChangeNotifier {
  InstalledContentRepository(this.database);
  final AppDatabase database;
  InstalledCatalog? catalog;
  final _history = <String, InstalledCatalog>{};
  String? error;
  Future<void>? _loading;
  Future<void>? _installation;
  bool _disposed = false;

  Future<void> initialize() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final row = await database.customSelect(
        '''SELECT p.* FROM content_packages p
        JOIN content_selection s ON s.server=p.server AND s.version_id=p.version_id WHERE s.id=1''',
      ).getSingleOrNull();
      final history = await database
          .customSelect('SELECT * FROM content_packages ORDER BY installed_at')
          .get();
      for (final saved in history) {
        final item = DownloadedContent(
          server: parseServerAddress(saved.read<String>('server')),
          directory: Directory(saved.read<String>('directory')),
          manifest: ContentManifest.fromJson(
            jsonDecode(saved.read<String>('manifest_json')) as ContentRow,
          ),
        );
        _history['${item.server}/${item.manifest.version.id}'] =
            InstalledCatalog(
              download: item,
              payload: saved.read<String>('payload_json'),
            );
      }
      if (row == null) return;
      final download = DownloadedContent(
        server: parseServerAddress(row.read<String>('server')),
        directory: Directory(row.read<String>('directory')),
        manifest: ContentManifest.fromJson(
          jsonDecode(row.read<String>('manifest_json')) as ContentRow,
        ),
      );
      await _verify(download);
      catalog = InstalledCatalog(
        download: download,
        payload: row.read<String>('payload_json'),
      );
      if (!_disposed) notifyListeners();
    } catch (_) {
      error = 'Не удалось открыть установленный пакет. Повторите загрузку материалов.';
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _verify(DownloadedContent download) async {
    final verifier = ContentDownloadRepository(
      directory: () async => download.directory,
    );
    try {
      await verifier.verify(download);
    } finally {
      verifier.dispose();
    }
  }

  Future<void> install(
    DownloadedContent download, {
    bool activate = true,
  }) async {
    if (_disposed || _installation != null) {
      throw const ApiException('Дождитесь завершения установки.');
    }
    final operation = _install(download, activate: activate);
    _installation = operation;
    try {
      await operation;
    } finally {
      _installation = null;
    }
  }

  Future<void> _install(
    DownloadedContent download, {
    required bool activate,
  }) async {
    await initialize();
    await _verify(download);
    final payload = await download.package.readAsString();
    final next = InstalledCatalog(download: download, payload: payload);
    for (final character in next.characters) {
      CharacterStrokes.fromJson(
        jsonDecode(
          await File.fromUri(Uri.parse(character.strokesPath!)).readAsString(),
        ) as ContentRow,
      );
    }
    final version = download.manifest.version;
    final server = download.server.toString();
    await database.transaction(() async {
      final previous = await database
          .customSelect(
            'SELECT sha256 FROM content_packages WHERE server=? AND version_id=?',
            variables: [Variable(server), Variable(version.id)],
          )
          .getSingleOrNull();
      if (previous != null &&
          previous.read<String>('sha256') != version.sha256) {
        throw const ApiException(
          'Опубликованная версия была изменена на сервере.',
        );
      }
      await database.customStatement(
        '''INSERT INTO content_packages
        (server,version_id,code,sha256,payload_json,manifest_json,directory,installed_at)
        VALUES(?,?,?,?,?,?,?,?) ON CONFLICT(server,version_id) DO UPDATE SET
        directory=excluded.directory,manifest_json=excluded.manifest_json''',
        [
          server,
          version.id,
          version.code,
          version.sha256,
          payload,
          jsonEncode(download.manifest.json),
          download.directory.path,
          DateTime.now().toUtc().toIso8601String(),
        ],
      );
      for (var position = 0; position < next.words.length; position++) {
        final word = next.words[position];
        await database
            .into(database.words)
            .insertOnConflictUpdate(
              WordsCompanion.insert(
                id: word.id,
                hanzi: word.hanzi,
                pinyin: word.pinyin,
                translation: word.translation,
                hskLevel: word.hskLevel,
                position: position,
              ),
            );
        await (database.delete(
          database.wordCategories,
        )..where((row) => row.wordId.equals(word.id))).go();
        await (database.delete(
          database.wordExamples,
        )..where((row) => row.wordId.equals(word.id))).go();
        for (final category in word.categories) {
          await database
              .into(database.wordCategories)
              .insert(
                WordCategoriesCompanion.insert(
                  wordId: word.id,
                  categoryCode: category.name,
                ),
              );
        }
        for (var index = 0; index < word.examples.length; index++) {
          final example = word.examples[index];
          await database
              .into(database.wordExamples)
              .insert(
                WordExamplesCompanion.insert(
                  id: '${word.id}-example-${index + 1}',
                  wordId: word.id,
                  position: index,
                  hanzi: example.hanzi,
                  pinyin: example.pinyin,
                  translation: example.translation,
                ),
              );
        }
      }
      for (final row in contentRows(download.manifest.json, 'identities')) {
        await database.customStatement(
          '''INSERT INTO content_links
          (server,version_id,kind,remote_id,local_id,stable_key,study_item_id) VALUES(?,?,?,?,?,?,?)
          ON CONFLICT(server,version_id,kind,remote_id) DO NOTHING''',
          [
            server,
            version.id,
            row['kind'],
            row['id'],
            localContentId(
              row['kind'] as String,
              row['stableKey'] as String,
              row['id'] as String,
            ),
            row['stableKey'],
            row['studyItemId'],
          ],
        );
      }
      if (activate) {
        await database.customStatement(
          '''INSERT INTO content_selection(id,server,version_id) VALUES(1,?,?)
        ON CONFLICT(id) DO UPDATE SET server=excluded.server,version_id=excluded.version_id''',
          [server, version.id],
        );
      }
      await linkStoredProgress(database);
    });
    if (activate) catalog = next;
    _history['$server/${version.id}'] = next;
    error = null;
    if (!_disposed) notifyListeners();
  }

  Future<List<Word>> reviewWords() async {
    await initialize();
    final words = {
      for (final word in await LocalWordRepository(database).getWords())
        word.id: word,
    };
    for (final saved in _history.values) {
      for (final word in saved.words) {
        words[word.id] = word;
      }
    }
    for (final word in catalog?.words ?? <Word>[]) {
      words[word.id] = word;
    }
    return words.values.toList();
  }

  List<StudyCharacter> reviewCharacters() {
    final items = {
      for (final character in studyCharacters) character.id: character,
    };
    for (final saved in _history.values) {
      for (final character in saved.characters) {
        items[character.id] = character;
      }
    }
    for (final character in catalog?.characters ?? <StudyCharacter>[]) {
      items[character.id] = character;
    }
    return items.values.toList();
  }

  Future<void> shutdown() async {
    _disposed = true;
    try {
      await _loading;
      await _installation;
    } catch (_) {
      return;
    } finally {
      super.dispose();
    }
  }
}

class CatalogWordRepository implements WordRepository {
  CatalogWordRepository(AppDatabase database, this.content)
    : _fallback = LocalWordRepository(database);
  final InstalledContentRepository content;
  final LocalWordRepository _fallback;
  @override
  Future<List<Word>> getWords() async {
    await content.initialize();
    final catalog = content.catalog;
    if (catalog != null) return catalog.words;
    return _fallback.getWords();
  }
}
