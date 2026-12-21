import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/accounts/account_repository.dart';
import 'package:flutter_application_1/accounts/api_client.dart';
import 'package:flutter_application_1/content/content_download_repository.dart';
import 'package:flutter_application_1/content/content_integrity.dart';
import 'package:flutter_application_1/content/content_version.dart';

import 'offline_test.dart' show FixtureClient, server;

void main() {
  test('U01 guest cannot submit progress', () async {
    final account = AccountRepository();
    addTearDown(account.dispose);
    await expectLater(
      account.authorizedRequest('/api/progress/results'),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)),
    );
  });
  for (final id in ['M01', 'M02', 'M03']) {
    test('$id media and download integrity', () async {
      final dir = await Directory.systemTemp.createTemp('media');
      final client = FixtureClient();
      final repo = ContentDownloadRepository(
        directory: () async => dir,
        client: client,
      );
      addTearDown(() async {
        repo.dispose();
        await dir.delete(recursive: true);
      });
      final version = ContentManifest.fromJson(client.manifest).version;
      Future<DownloadedContent> fetch({bool stop = false}) {
        final cancel = ApiCancellation();
        return repo.download(
          server,
          version,
          cancellation: cancel,
          onProgress: (received, total) {
            if (stop && received > 0) cancel.cancel();
          },
        );
      }

      if (id == 'M03') {
        await expectLater(fetch(stop: true), throwsA(isA<DownloadCancelled>()));
        expect(await repo.downloaded(server), isEmpty);
      }
      final content = await fetch();
      await repo.verify(content);
      if (id == 'M03') {
        expect(await repo.downloaded(server), hasLength(1));
        return;
      }
      final files = content.manifest.files
          .where((f) => f.path.endsWith('.ogg'))
          .toList();
      final file = content.file(files.first);
      final check = ContentIntegrity(content);
      if (id == 'M01') {
        await file.delete();
      } else {
        final bytes = await file.readAsBytes();
        bytes[0] ^= 1;
        await file.writeAsBytes(bytes);
      }
      await expectLater(
        check.verifyFiles([file.absolute.uri.toString()]),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'reason',
            contains(id == 'M01' ? 'недоступен' : 'повреждён'),
          ),
        ),
      );
      await check.verifyFiles([
        content.file(files.last).absolute.uri.toString(),
      ]);
    });
  }
}
