import 'package:pond/core/result/result.dart';
import 'package:pond/core/storage/app_database.dart';
import 'package:pond/core/storage/storage_guard.dart';
import 'package:pond/features/saved/platform/models/saved_story_row.dart';
import 'package:sqflite/sqflite.dart';

/// SQL for saved stories and their tags. It only reads and writes rows;
/// normalising tags and deciding what to save is the repository's job.
class SavedDao {
  SavedDao(this._appDatabase);

  static const _stories = 'saved_stories';
  static const _tags = 'saved_tags';

  final AppDatabase _appDatabase;

  Database get _db => _appDatabase.db;

  /// Every saved story, newest save first, with its tags (sorted by name).
  Future<Result<List<SavedStoryRow>>> readAll() => guardStorage(() async {
        final rows = await _db.query(_stories, orderBy: 'saved_at DESC');
        final tagRows = await _db.query(_tags, orderBy: 'tag ASC');
        final tagsById = <int, List<String>>{};
        for (final row in tagRows) {
          tagsById
              .putIfAbsent(row['story_id']! as int, () => [])
              .add(row['tag']! as String);
        }
        return [
          for (final row in rows)
            SavedStoryRow.fromMap(
              row,
              tags: tagsById[row['story_id']! as int] ?? const [],
            ),
        ];
      });

  /// Just the ids, for "is this story saved?" on every row.
  Future<Result<Set<int>>> readIds() => guardStorage(() async {
        final rows = await _db.query(_stories, columns: ['story_id']);
        return {for (final row in rows) row['story_id']! as int};
      });

  /// Inserts [row], or replaces the story with the same id, tags included.
  Future<Result<void>> save(SavedStoryRow row) => guardStorage<void>(
        () => _db.transaction<void>((txn) async {
          await txn.insert(
            _stories,
            row.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          await _replaceTags(txn, row.storyId, row.tags);
        }),
      );

  Future<Result<void>> remove(int storyId) => guardStorage<void>(
        () => _db.transaction<void>((txn) async {
          await txn.delete(_stories, where: 'story_id = ?', whereArgs: [storyId]);
          await txn.delete(_tags, where: 'story_id = ?', whereArgs: [storyId]);
        }),
      );

  Future<Result<void>> setNote(int storyId, String note) => guardStorage<void>(
        () => _db.update(
          _stories,
          {'note': note},
          where: 'story_id = ?',
          whereArgs: [storyId],
        ),
      );

  Future<Result<void>> setTags(int storyId, List<String> tags) =>
      guardStorage<void>(
        () => _db.transaction<void>(
          (txn) => _replaceTags(txn, storyId, tags),
        ),
      );

  static Future<void> _replaceTags(
    Transaction txn,
    int storyId,
    List<String> tags,
  ) async {
    await txn.delete(_tags, where: 'story_id = ?', whereArgs: [storyId]);
    for (final tag in tags) {
      await txn.insert(
        _tags,
        {'story_id': storyId, 'tag': tag},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }
}
