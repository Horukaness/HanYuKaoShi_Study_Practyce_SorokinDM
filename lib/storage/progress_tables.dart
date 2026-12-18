import 'package:drift/drift.dart';

const progressTables = [
  '''CREATE TABLE IF NOT EXISTS progress_identity (
    id INTEGER PRIMARY KEY CHECK(id=1), profile_key TEXT NOT NULL,
    device_id TEXT NOT NULL, capture_enabled INTEGER NOT NULL DEFAULT 1 CHECK(capture_enabled IN (0,1)))''',
  '''CREATE TABLE IF NOT EXISTS progress_outbox (
    sequence INTEGER PRIMARY KEY AUTOINCREMENT,
    event_id TEXT NOT NULL UNIQUE, device_id TEXT NOT NULL,
    profile_key TEXT NOT NULL, kind TEXT NOT NULL, source_id TEXT NOT NULL,
    content_version TEXT NOT NULL, payload_json TEXT NOT NULL CHECK(json_valid(payload_json)),
    created_at TEXT NOT NULL, acknowledged_at TEXT,
    UNIQUE(kind,source_id))''',
  '''CREATE TABLE IF NOT EXISTS progress_links (
    source_kind TEXT NOT NULL, source_id TEXT NOT NULL,
    local_version TEXT NOT NULL, server TEXT NOT NULL, version_id TEXT NOT NULL,
    entity_kind TEXT NOT NULL, local_id TEXT NOT NULL, remote_id TEXT NOT NULL, study_item_id TEXT,
    PRIMARY KEY(source_kind,source_id,local_version,server,version_id,entity_kind,local_id),
    FOREIGN KEY(server,version_id,entity_kind,remote_id)
      REFERENCES content_links(server,version_id,kind,remote_id) ON DELETE RESTRICT)''',
  'CREATE INDEX IF NOT EXISTS progress_pending ON progress_outbox(acknowledged_at,created_at)',
  '''CREATE TABLE IF NOT EXISTS progress_delivery (
    event_id TEXT PRIMARY KEY REFERENCES progress_outbox(event_id) ON DELETE RESTRICT,
    request_json TEXT NOT NULL CHECK(json_valid(request_json)))''',
];

class ProgressSource {
  const ProgressSource(
    this.table,
    this.kind,
    this.version,
    this.columns, {
    this.condition = '1',
  });
  final String table;
  final String kind;
  final String version;
  final List<String> columns;
  final String condition;
}

const progressSources = [
  ProgressSource('exercise_results', 'exercise', 'content_version', [
    'id',
    'lesson_id',
    'exercise_id',
    'content_version',
    'selected_answer',
    'correct_answer',
    'completed_at',
    'exercise_type',
    'correct_count',
    'question_count',
    'answers_json',
  ], condition: "exercise_type NOT IN ('mockExam','examSection')"),
  ProgressSource('diagnostic_attempts', 'diagnostic', 'content_version', [
    'id',
    'completed_at',
    'content_version',
    'rubric_version',
    'recommended_level',
    'correct_count',
    'question_count',
    'responses_json',
  ]),
  ProgressSource('exam_attempts', 'exam', 'content_version', [
    'id',
    'paper_id',
    'content_version',
    'status',
    'session_json',
  ], condition: "status='completed'"),
];

Future<void> linkStoredProgress(DatabaseConnectionUser database) async {
  await database.customStatement(
    r'''INSERT OR IGNORE INTO progress_links
    (source_kind,source_id,local_version,server,version_id,entity_kind,local_id,remote_id,study_item_id)
    SELECT o.kind,o.source_id,o.content_version,l.server,l.version_id,l.kind,l.local_id,l.remote_id,l.study_item_id
    FROM progress_outbox o JOIN content_packages p ON p.version_id=o.content_version
    JOIN content_links l ON l.server=p.server AND l.version_id=p.version_id
    WHERE (SELECT count(*) FROM content_packages p2 WHERE p2.version_id=o.content_version)=1
    AND (EXISTS(SELECT 1 FROM json_tree(o.payload_json) j WHERE j.type='text' AND (j.value=l.local_id OR j.value=l.remote_id))
      OR EXISTS(SELECT 1 FROM json_tree(COALESCE(json_extract(o.payload_json,
        CASE o.kind WHEN 'exam' THEN '$.session_json' WHEN 'diagnostic' THEN '$.responses_json' ELSE '$.answers_json' END),'[]')) j
        WHERE j.type='text' AND (j.value=l.local_id OR j.value=l.remote_id)))''',
  );
  await database.customStatement('''INSERT OR IGNORE INTO progress_links
    (source_kind,source_id,local_version,server,version_id,entity_kind,local_id,remote_id,study_item_id)
    SELECT 'srs',s.id,l.version_id,l.server,l.version_id,l.kind,l.local_id,l.remote_id,l.study_item_id
    FROM srs_cards s JOIN content_links l ON l.kind=s.item_type AND l.local_id=s.item_id
    WHERE l.study_item_id IS NOT NULL''');
}
