import 'package:pond/core/cache/cache_entry.dart';
import 'package:pond/core/cache/cache_store.dart';
import 'package:pond/core/result/result.dart';

/// A bounded in-memory cache that evicts the least recently used entry.
/// A Dart map keeps insertion order, so the first key is always the one
/// untouched the longest.
class MemoryCacheStore implements CacheStore {
  MemoryCacheStore({this.maxEntries = 500, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final int maxEntries;
  final DateTime Function() _clock;
  final Map<String, CacheEntry> _entries = {};

  @override
  Future<Result<CacheEntry?>> read(String key) async {
    final entry = _entries.remove(key);
    if (entry != null) _entries[key] = entry; // now the most recently used
    return Success<CacheEntry?>(entry);
  }

  @override
  Future<Result<void>> write(CacheEntry entry) async {
    _entries.remove(entry.key);
    _entries[entry.key] = entry;
    _trimTo(maxEntries);
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> delete(String key) async {
    _entries.remove(key);
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> deleteByPrefix(String prefix) async {
    _entries.removeWhere((key, _) => key.startsWith(prefix));
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> deleteExpired() async {
    final now = _clock();
    _entries.removeWhere((_, entry) => !entry.isFresh(now));
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> prune({required int maxEntries}) async {
    _trimTo(maxEntries);
    return const Success<void>(null);
  }

  void _trimTo(int limit) {
    while (_entries.length > limit) {
      _entries.remove(_entries.keys.first);
    }
  }
}