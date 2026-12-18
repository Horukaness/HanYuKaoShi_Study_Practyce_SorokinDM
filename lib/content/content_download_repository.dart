import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

import '../accounts/api_client.dart';
import 'content_version.dart';

class ContentDownloadRepository {
  ContentDownloadRepository({
    required this.directory,
    ApiClient? client,
    this.accessToken,
  }) : _client = client ?? ApiClient();

  final Future<Directory> Function() directory;
  final ApiClient _client;
  final String? accessToken;

  Future<Directory> _root() async =>
      Directory('${(await directory()).path}/content_downloads')
          .create(recursive: true);

  Future<List<ContentVersion>> versions(Uri server) async {
    final response = await _client.request(
      server,
      '/api/content/versions?limit=100',
      token: accessToken,
      maxResponseBytes: 1024 * 1024,
    );
    return (response['versions'] as List)
        .map((item) => ContentVersion.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<DownloadedContent>> downloaded(Uri server) async {
    final root = await _root();
    final result = <DownloadedContent>[];
    await for (final entity in root.list(followLinks: false)) {
      if (entity is! Directory ||
          entity.path.replaceAll('\\', '/').split('/').last.startsWith('.')) {
        continue;
      }
      try {
        final receiptFile = File('${entity.path}/receipt.json');
        if (!await receiptFile.exists()) continue;
        final receipt = jsonDecode(
          await receiptFile.readAsString(),
        ) as Map<String, dynamic>;
        if (receipt['server'] != server.toString()) continue;
        final manifest = ContentManifest.fromJson(
          jsonDecode(await File('${entity.path}/manifest.json').readAsString())
              as Map<String, dynamic>,
        );
        final item = DownloadedContent(
          server: server,
          directory: entity,
          manifest: manifest,
        );
        if (await item.package.exists()) result.add(item);
      } on IOException {
        continue;
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      }
    }
    return result;
  }

  Future<DownloadedContent> download(
    Uri server,
    ContentVersion version, {
    required ApiCancellation cancellation,
    required void Function(int received, int total) onProgress,
  }) async {
    cancellation.check();
    final json = await _client.request(
      server,
      '/api/content/versions/${version.id}/manifest',
      token: accessToken,
      maxResponseBytes: 8 * 1024 * 1024,
      cancellation: cancellation,
    );
    final manifest = ContentManifest.fromJson(json);
    if (manifest.version.id != version.id ||
        manifest.version.sha256 != version.sha256 ||
        manifest.version.packageBytes != version.packageBytes ||
        manifest.version.mediaBytes != version.mediaBytes) {
      throw const ApiException(
        'Состав версии изменился. Обновите список материалов.',
      );
    }
    final root = await _root();
    final downloadId = const Uuid().v4();
    final temporary = await Directory('${root.path}/.partial-$downloadId')
        .create();
    var finished = false;
    try {
      await Directory('${temporary.path}/files').create();
      final total = version.packageBytes + version.mediaBytes;
      var completed = 0;
      onProgress(0, total);
      await _client.download(
        server,
        '/api/content/versions/${version.id}/package',
        token: accessToken,
        File('${temporary.path}/package.json'),
        expectedBytes: version.packageBytes,
        expectedHash: version.sha256,
        cancellation: cancellation,
        onProgress: (received) => onProgress(received, total),
      );
      completed += version.packageBytes;
      for (final file in manifest.files) {
        await _client.download(
          server,
          '/api/content/versions/${version.id}/files/${file.id}',
          token: accessToken,
          File('${temporary.path}/files/${file.filename}'),
          expectedBytes: file.bytes,
          expectedHash: file.sha256,
          cancellation: cancellation,
          onProgress: (received) => onProgress(completed + received, total),
        );
        completed += file.bytes;
      }
      cancellation.check();
      final package = jsonDecode(
        await File('${temporary.path}/package.json').readAsString(),
      ) as Map<String, dynamic>;
      if ((package['contentVersion'] as Map)['id'] != version.id ||
          package['schemaVersion'] != version.schemaVersion) {
        throw const ApiException(
          'Версия скачанного пакета не совпадает с каталогом.',
        );
      }
      await File('${temporary.path}/manifest.json')
          .writeAsString(jsonEncode(json), flush: true);
      await File('${temporary.path}/receipt.json').writeAsString(
        jsonEncode({
          'server': server.toString(),
          'downloadedAt': DateTime.now().toUtc().toIso8601String(),
        }),
        flush: true,
      );
      cancellation.check();
      final destination = '${root.path}/$downloadId';
      final saved = await temporary.rename(destination);
      finished = true;
      onProgress(total, total);
      return DownloadedContent(
        server: server,
        directory: saved,
        manifest: manifest,
      );
    } finally {
      if (!finished && await temporary.exists()) {
        var rootPath = (await root.resolveSymbolicLinks()).replaceAll(
          '\\',
          '/',
        );
        var temporaryPath = (await temporary.resolveSymbolicLinks()).replaceAll(
          '\\',
          '/',
        );
        if (Platform.isWindows) {
          rootPath = rootPath.toLowerCase();
          temporaryPath = temporaryPath.toLowerCase();
        }
        if (!temporaryPath.startsWith('$rootPath/')) {
          throw StateError('Некорректный путь загрузки');
        }
        await temporary.delete(recursive: true);
      }
    }
  }

  Future<void> verify(DownloadedContent content) async {
    Future<void> verifyFile(File file, int bytes, String hash) async {
      if (!await file.exists() ||
          await file.length() != bytes ||
          (await sha256.bind(file.openRead()).first).toString() != hash) {
        throw const ApiException(
          'Скачанные материалы повреждены. Повторите загрузку.',
        );
      }
    }

    await verifyFile(
      content.package,
      content.manifest.version.packageBytes,
      content.manifest.version.sha256,
    );
    for (final file in content.manifest.files) {
      await verifyFile(content.file(file), file.bytes, file.sha256);
    }
  }

  void dispose() => _client.close();
}
