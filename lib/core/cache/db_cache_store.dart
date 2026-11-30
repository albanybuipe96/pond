import 'package:pond/core/cache/cache_entry.dart';
import 'package:pond/core/cache/cache_store.dart';
import 'package:pond/core/result/result.dart';
import 'package:pond/core/storage/app_database.dart';
import 'package:pond/core/storage/storage_guard.dart';
import 'package:sqflite/sqflite.dart';

class DbCacheStore implements CacheStore {
  DbCacheStore(this._appDatabase, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  static const _table = 'cache_entries';

  final AppDatabase _appDatabase;
  final DateTime Function() _clock;

  Database get _db => _appDatabase.db;

  @override
  Future<Result<CacheEntry?>> read(String key) => guardStorage(() async {
    final rows = await _db.query(
      _table,
      where: 'cache_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  });

  @override
  Future<Result<void>> write(CacheEntry entry) => guardStorage<void>(
        () => _db.insert(
      _table,
      _toRow(entry),
      conflictAlgorithm: ConflictAlgorithm.replace,
    ),
  );

  @override
  Future<Result<void>> delete(String key) => guardStorage<void>(
        () => _db.delete(_table, where: 'cache_key = ?', whereArgs: [key]),
  );

  /// Uses substr rather than LIKE so '%' and '_' in a prefix need no escaping.
  @override
  Future<Result<void>> deleteByPrefix(String prefix) => guardStorage<void>(
        () => _db.delete(
      _table,
      where: 'substr(cache_key, 1, ?) = ?',
      whereArgs: [prefix.length, prefix],
    ),
  );

  @override
  Future<Result<void>> deleteExpired() => guardStorage<void>(
        () => _db.delete(
      _table,
      where: 'expires_at <= ?',
      whereArgs: [_clock().millisecondsSinceEpoch],
    ),
  );

  @override
  Future<Result<void>> prune({required int maxEntries}) => guardStorage<void>(
        () => _db.rawDelete(
      'DELETE FROM $_table WHERE cache_key NOT IN ('
          'SELECT cache_key FROM $_table ORDER BY fetched_at DESC LIMIT ?)',
      [maxEntries],
    ),
  );

  Map<String, Object?> _toRow(CacheEntry entry) => {
    'cache_key': entry.key,
    'payload': entry.payload,
    'fetched_at': entry.fetchedAt.millisecondsSinceEpoch,
    'expires_at': entry.expiresAt.millisecondsSinceEpoch,
  };

  CacheEntry _fromRow(Map<String, Object?> row) => CacheEntry(
    key: row['cache_key']! as String,
    payload: row['payload']! as String,
    fetchedAt: DateTime.fromMillisecondsSinceEpoch(
      row['fetched_at']! as int,
    ),
    expiresAt: DateTime.fromMillisecondsSinceEpoch(
      row['expires_at']! as int,
    ),
  );
}