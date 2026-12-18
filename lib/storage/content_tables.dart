const contentTables = [
  '''CREATE TABLE IF NOT EXISTS content_packages (
    server TEXT NOT NULL, version_id TEXT NOT NULL, code TEXT NOT NULL,
    sha256 TEXT NOT NULL, payload_json TEXT NOT NULL, manifest_json TEXT NOT NULL,
    directory TEXT NOT NULL, installed_at TEXT NOT NULL,
    PRIMARY KEY (server, version_id))''',
  '''CREATE TABLE IF NOT EXISTS content_selection (
    id INTEGER NOT NULL PRIMARY KEY CHECK(id=1), server TEXT NOT NULL, version_id TEXT NOT NULL,
    FOREIGN KEY(server,version_id) REFERENCES content_packages(server,version_id) ON DELETE RESTRICT)''',
  '''CREATE TABLE IF NOT EXISTS content_links (
    server TEXT NOT NULL, version_id TEXT NOT NULL, kind TEXT NOT NULL,
    remote_id TEXT NOT NULL, local_id TEXT NOT NULL, stable_key TEXT NOT NULL, study_item_id TEXT,
    PRIMARY KEY(server,version_id,kind,remote_id),
    FOREIGN KEY(server,version_id) REFERENCES content_packages(server,version_id) ON DELETE RESTRICT)''',
];
