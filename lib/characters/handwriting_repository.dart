import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'ink_stroke.dart';

abstract interface class HandwritingRepository {
  Future<List<InkStroke>> load(String characterId);
  Future<void> save(String characterId, List<InkStroke> ink);
}

class LocalHandwritingRepository implements HandwritingRepository {
  LocalHandwritingRepository({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file(String characterId) async {
    if (!RegExp(
      r'^(?:[0-9a-f]{4,6}|[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})$',
    ).hasMatch(characterId)) {
      throw ArgumentError.value(characterId, 'characterId');
    }
    final base = await _directory();
    final directory = Directory('${base.path}/handwriting');
    await directory.create(recursive: true);
    return File('${directory.path}/$characterId.json');
  }

  @override
  Future<List<InkStroke>> load(String characterId) async {
    final file = await _file(characterId);
    if (!await file.exists()) return [];
    final json = jsonDecode(await file.readAsString());
    if (json is! Map<String, dynamic> ||
        json['version'] != 1 ||
        json['characterId'] != characterId ||
        json['ink'] is! List) {
      throw const FormatException('Неверный формат рисунка');
    }
    return (json['ink'] as List)
        .map((stroke) => InkStroke.fromJson(stroke as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(String characterId, List<InkStroke> ink) async {
    final content = jsonEncode({
      'version': 1,
      'characterId': characterId,
      'ink': ink
          .map((stroke) => InkStroke.fromJson(stroke.toJson()).toJson())
          .toList(),
    });
    final file = await _file(characterId);
    final temporary = File('${file.path}.${const Uuid().v4()}.tmp');
    try {
      await temporary.writeAsString(content, flush: true);
      await temporary.rename(file.path);
    } finally {
      if (await temporary.exists()) await temporary.delete();
    }
  }
}
