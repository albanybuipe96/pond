import 'package:pond/core/cache/cache_entry.dart';
import 'package:pond/core/result/result.dart';

abstract interface class CacheStore {
  /// The entry under [key], expired or not, or null if there is none.
  /// Callers decide what to do with a stale entry via [CacheEntry.isFresh].
  Future<Result<CacheEntry?>> read(String key);

  Future<Result<void>> write(CacheEntry entry);

  Future<Result<void>> delete(String key);

  /// Removes every entry whose key starts with [prefix], e.g. 'hn:item:'.
  Future<Result<void>> deleteByPrefix(String prefix);

  /// Removes entries that are past their expiry.
  Future<Result<void>> deleteExpired();

  /// Keeps only the [maxEntries] most recently fetched entries.
  Future<Result<void>> prune({required int maxEntries});
}