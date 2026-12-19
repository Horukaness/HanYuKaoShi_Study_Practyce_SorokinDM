import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import '../accounts/api_client.dart';
import 'content_version.dart';

class ContentIntegrity {
  const ContentIntegrity(this.download);
  final DownloadedContent download;

  void verifyPayload(String payload) {
    final bytes = utf8.encode(payload);
    if (bytes.length != download.manifest.version.packageBytes ||
        sha256.convert(bytes).toString() != download.manifest.version.sha256) {
      throw const ApiException(
        'Повреждён учебный каталог. Загрузите пакет повторно.',
      );
    }
  }

  Future<void> verifyFiles(Iterable<String> paths) async {
    for (final path in paths.toSet()) {
      final uri = Uri.tryParse(path);
      if (uri?.scheme != 'file') continue;
      ContentFile? entry;
      for (final file in download.manifest.files) {
        if (download.file(file).absolute.uri == uri) {
          entry = file;
          break;
        }
      }
      if (entry == null) {
        throw const ApiException(
          'Файл не относится к выбранной версии материалов.',
        );
      }
      try {
        final file = download.file(entry);
        if (await file.length() != entry.bytes ||
            (await sha256.bind(file.openRead()).first).toString() !=
                entry.sha256) {
          throw const ApiException(
            'Учебный файл повреждён. Загрузите пакет повторно.',
          );
        }
      } on FileSystemException {
        throw const ApiException(
          'Учебный файл недоступен. Загрузите пакет повторно.',
        );
      }
    }
  }
}
