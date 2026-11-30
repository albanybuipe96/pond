import 'package:pond/core/storage/migration.dart';

/// Creates the cache table. Core owns this one, so it takes version 1;
/// features should start their migrations at 2.
const cacheMigration = Migration(
  version: 1,
  statements: [
    '''
    CREATE TABLE cache_entries (
      cache_key  TEXT PRIMARY KEY,
      payload    TEXT NOT NULL,
      fetched_at INTEGER NOT NULL,
      expires_at INTEGER NOT NULL
    )
    ''',
    'CREATE INDEX idx_cache_entries_fetched_at ON cache_entries(fetched_at)',
    'CREATE INDEX idx_cache_entries_expires_at ON cache_entries(expires_at)',
  ],
);