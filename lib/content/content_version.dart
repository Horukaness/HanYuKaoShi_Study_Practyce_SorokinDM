import 'dart:io';

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);
final _hash = RegExp(r'^[0-9a-f]{64}$');

class ContentVersion {
  ContentVersion.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      code = json['code'] as String,
      schemaVersion = json['schemaVersion'] as int,
      packageBytes = json['packageBytes'] as int,
      mediaBytes = json['mediaBytes'] as int,
      sha256 = json['sha256'] as String,
      wordCount = json['wordCount'] as int,
      lessonCount = json['lessonCount'] as int,
      taskCount = json['taskCount'] as int {
    if (!_uuid.hasMatch(id) ||
        !_hash.hasMatch(sha256) ||
        schemaVersion < 1 ||
        schemaVersion > 2 ||
        packageBytes < 1 ||
        packageBytes > 64 * 1024 * 1024 ||
        mediaBytes < 0 ||
        mediaBytes > 2 * 1024 * 1024 * 1024) {
      throw const FormatException('Неподдерживаемая версия учебного пакета');
    }
  }

  final String id;
  final String code;
  final int schemaVersion;
  final int packageBytes;
  final int mediaBytes;
  final String sha256;
  final int wordCount;
  final int lessonCount;
  final int taskCount;
}

class ContentFile {
  ContentFile.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      path = json['path'] as String,
      bytes = json['bytes'] as int,
      sha256 = json['sha256'] as String {
    if (!_uuid.hasMatch(id) || !_hash.hasMatch(sha256) || bytes < 1) {
      throw const FormatException('Некорректное описание учебного файла');
    }
  }

  final String id;
  final String path;
  final int bytes;
  final String sha256;

  String get filename {
    final extension = path.split('.').last.toLowerCase();
    const extensions = {
      'mp3',
      'ogg',
      'wav',
      'png',
      'jpg',
      'jpeg',
      'webp',
      'json',
    };
    return '$id.${extensions.contains(extension) ? extension : 'bin'}';
  }
}

class ContentManifest {
  ContentManifest.fromJson(this.json)
    : version = ContentVersion.fromJson(
        json['version'] as Map<String, dynamic>,
      ),
      files = (json['files'] as List)
          .map((file) => ContentFile.fromJson(file as Map<String, dynamic>))
          .toList() {
    if (files.length > 10000 ||
        files.map((file) => file.id).toSet().length != files.length ||
        files.fold<int>(0, (total, file) => total + file.bytes) !=
            version.mediaBytes) {
      throw const FormatException('Некорректный состав учебного пакета');
    }
  }

  final Map<String, dynamic> json;
  final ContentVersion version;
  final List<ContentFile> files;
}

class DownloadedContent {
  const DownloadedContent({
    required this.server,
    required this.directory,
    required this.manifest,
  });
  final Uri server;
  final Directory directory;
  final ContentManifest manifest;
  File get package => File('${directory.path}/package.json');
  File file(ContentFile entry) =>
      File('${directory.path}/files/${entry.filename}');
}
