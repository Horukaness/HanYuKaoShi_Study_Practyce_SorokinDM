import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/storage/app_database.dart';
import 'package:flutter_application_1/content/content_download_repository.dart';
import 'package:flutter_application_1/content/content_version.dart';
import 'package:flutter_application_1/content/installed_content_repository.dart';
import 'package:flutter_application_1/accounts/account_repository.dart';
import 'package:flutter_application_1/accounts/account_session.dart';
import 'package:flutter_application_1/accounts/api_client.dart';
import 'package:flutter_application_1/lessons/local_exercise_result_repository.dart';
import 'package:flutter_application_1/lessons/exercise_result.dart';
import 'package:flutter_application_1/lessons/exercise_answer.dart';
import 'package:flutter_application_1/progress/progress_queue.dart';
import 'package:flutter_application_1/progress/progress_sync.dart';

final server = Uri.parse('https://localhost:7443');

class TestAccount extends Fake implements AccountRepository {
  bool online = false;
  final events = <String, String>{};
  int attempts = 0;
  @override
  String get storageKey => 'test-user';
  @override
  AccountSession get session => AccountSession(
    server: server,
    profile: const AccountProfile(
      id: 'test-user',
      email: 'a@example.org',
      displayName: 'Test',
      role: 'user',
    ),
    tokens: SessionTokens(
      accessToken: 'test',
      refreshToken: 'test',
      accessExpiresAt: DateTime.utc(2100),
      refreshExpiresAt: DateTime.utc(2100),
    ),
  );
  @override
  Future<Map<String, dynamic>> authorizedRequest(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
    int maxResponseBytes = 65536,
    String? storageKey,
  }) async {
    if (!online) throw const ApiException('offline');
    if (path != '/api/progress/results') return {};
    final key = body!['eventId'] as String;
    final saved = events.putIfAbsent(key, () => jsonEncode(body));
    if (saved != jsonEncode(body)) throw StateError('changed payload');
    if (++attempts == 1) throw const ApiException('lost acknowledgement');
    return {'confirmed': true, 'eventId': key, 'sourceId': body['sourceId']};
  }
}

class FixtureClient extends ApiClient {
  final manifest = jsonDecode(
    File('test/fixture/manifest.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final package = File('test/fixture/package.json').readAsBytesSync();
  @override
  Future<Map<String, dynamic>> request(
    Uri server,
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
    String? token,
    int maxResponseBytes = 65536,
    ApiCancellation? cancellation,
  }) async => manifest;
  @override
  Future<void> download(
    Uri server,
    String path,
    File destination, {
    String? token,
    required int expectedBytes,
    required String expectedHash,
    required ApiCancellation cancellation,
    required void Function(int) onProgress,
  }) async {
    final bytes = path.endsWith('/package')
        ? package
        : await File('test/fixture/files/${destination.uri.pathSegments.last}')
              .readAsBytes();
    expect(sha256.convert(bytes).toString(), expectedHash);
    await destination.writeAsBytes(bytes);
    onProgress(bytes.length);
  }
}

void main() {
  test(
    'Offline lesson, SQLite reopen, dropped acknowledgement, retry and update',
    () async {
      final dir = await Directory.systemTemp.createTemp('hanyu');
      final client = FixtureClient();
      final account = TestAccount();
      final downloads = ContentDownloadRepository(
        directory: () async => dir,
        client: client,
      );
      Future<DownloadedContent> fetch() => downloads.download(
        server,
        ContentManifest.fromJson(client.manifest).version,
        cancellation: ApiCancellation(),
        onProgress: (_, _) {},
      );
      AppDatabase open() => AppDatabase(
        NativeDatabase(File('${dir.path}/study.db')),
        account.storageKey,
      );
      var db = open();
      addTearDown(() async {
        downloads.dispose();
        await db.close();
        await dir.delete(recursive: true);
      });
      var store = InstalledContentRepository(db);
      final package = await fetch();
      await store.install(package);
      final catalog = store.catalog!;
      final lesson = catalog.lessons.firstWhere(
        (l) => l.tasks.any((q) => q.kind == 'choice'),
      );
      final q = lesson.tasks.firstWhere((t) => t.kind == 'choice');
      final choice = q.options.firstWhere((o) => o.correct);
      await LocalExerciseResultRepository(db).save(
        ExerciseResult(
          id: '08ef460c-0778-4031-bc87-28c31084c055',
          lessonId: lesson.id,
          exerciseId: q.id,
          contentVersion: catalog.versionId,
          selectedAnswer: choice.text,
          correctAnswer: q.correctAnswer,
          completedAt: DateTime.now().toUtc(),
          answers: [
            ExerciseAnswer(
              question: q.prompt,
              questionId: q.id,
              selectedAnswer: choice.text,
              selectedOptionId: choice.id,
              correctAnswer: q.correctAnswer,
              explanation: q.explanation,
            ),
          ],
        ),
      );
      await ProgressSync(db, account, account.storageKey).synchronize();
      final event = (await ProgressQueue(db).pending()).single;
      store.dispose();
      await db.close();
      db = open();
      store = InstalledContentRepository(db);
      await store.initialize();
      expect(store.catalog!.versionId, catalog.versionId);
      expect((await ProgressQueue(db).pending()).single.id, event.id);
      account.online = true;
      final sync = ProgressSync(db, account, account.storageKey);
      await sync.synchronize();
      expect(account.attempts, 1, reason: sync.error);
      expect((await ProgressQueue(db).pending()).single.id, event.id);
      await sync.synchronize();
      expect(await ProgressQueue(db).pending(), isEmpty, reason: sync.error);
      expect(account.attempts, 2);
      expect(account.events.keys, [event.id]);
      final old = catalog.versionId;
      const next = '887aeea7-1873-4fcb-89d4-0da1a1f45441';
      final bytes = utf8.encode(
        utf8.decode(client.package).replaceAll(old, next),
      );
      client.package.setAll(0, bytes);
      client.manifest['version']
        ..['id'] = next
        ..['code'] = 'hanyu-2'
        ..['sha256'] = sha256.convert(bytes).toString();
      await store.install(await fetch());
      expect(store.catalog!.versionId, next);
      expect(store.version(old), isNotNull);
      expect(
        (await db.select(db.exerciseResults).get()).single.contentVersion,
        old,
      );
      store.dispose();
    },
  );
}
