import 'dart:convert';

import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import '../storage/progress_tables.dart';

class ProgressEvent {
  ProgressEvent(QueryRow row, this.references)
    : id = row.read<String>('event_id'),
      deviceId = row.read<String>('device_id'),
      profileKey = row.read<String>('profile_key'),
      kind = row.read<String>('kind'),
      sourceId = row.read<String>('source_id'),
      contentVersion = row.read<String>('content_version'),
      payload = Map<String, dynamic>.unmodifiable(
        jsonDecode(row.read<String>('payload_json')) as Map<String, dynamic>,
      );

  final String id;
  final String deviceId;
  final String profileKey;
  final String kind;
  final String sourceId;
  final String contentVersion;
  final Map<String, dynamic> payload;
  final List<Map<String, dynamic>> references;

  String? get server =>
      references.isEmpty ? null : references.first['server'] as String;
  String? get versionId =>
      references.isEmpty ? null : references.first['version_id'] as String;
  bool get hasContentMapping => references.isNotEmpty;
}

class ProgressQueue {
  ProgressQueue(this.database);
  final AppDatabase database;

  Future<List<ProgressEvent>> pending({int limit = 100}) async {
    if (limit < 1 || limit > 1000) throw ArgumentError.value(limit, 'limit');
    await linkStoredProgress(database);
    final rows = await database
        .customSelect(
          '''SELECT * FROM progress_outbox WHERE acknowledged_at IS NULL
      ORDER BY sequence LIMIT ?''',
          variables: [Variable(limit)],
        )
        .get();
    return [for (final row in rows) ProgressEvent(row, await _references(row))];
  }

  Future<List<Map<String, dynamic>>> _references(QueryRow event) async {
    final rows = await database
        .customSelect(
          '''SELECT * FROM progress_links
      WHERE source_kind=? AND source_id=? AND local_version=?''',
          variables: [
            Variable(event.read<String>('kind')),
            Variable(event.read<String>('source_id')),
            Variable(event.read<String>('content_version')),
          ],
        )
        .get();
    return List.unmodifiable(
      rows.map((row) => Map<String, dynamic>.unmodifiable(row.data)),
    );
  }
}
