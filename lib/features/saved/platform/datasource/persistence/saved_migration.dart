import 'package:pond/core/storage/migration.dart';

/// Creates the saved-stories tables. Core's cache table is version 1, so the
/// first feature migration is 2; the next feature must use 3.
///
/// A story is stored whole (not just its id) so the Saved tab works offline
/// and after the story drops off every feed. Tags live in their own table,
/// one row per tag, so they can be filtered with an index.
const savedMigration = Migration(
  version: 2,
  statements: [
    '''
    CREATE TABLE saved_stories (
      story_id      INTEGER PRIMARY KEY,
      title         TEXT NOT NULL,
      url           TEXT,
      body          TEXT,
      author        TEXT NOT NULL,
      score         INTEGER NOT NULL,
      comment_count INTEGER NOT NULL,
      posted_at     INTEGER NOT NULL,
      type          TEXT NOT NULL,
      saved_at      INTEGER NOT NULL,
      note          TEXT NOT NULL DEFAULT ''
    )
    ''',
    'CREATE INDEX idx_saved_stories_saved_at ON saved_stories(saved_at)',
    '''
    CREATE TABLE saved_tags (
      story_id INTEGER NOT NULL,
      tag      TEXT NOT NULL,
      PRIMARY KEY (story_id, tag)
    )
    ''',
    'CREATE INDEX idx_saved_tags_tag ON saved_tags(tag)',
  ],
);
