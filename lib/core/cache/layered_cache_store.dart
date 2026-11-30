import 'package:pond/core/cache/cache_entry.dart';
import 'package:pond/core/cache/cache_store.dart';
import 'package:pond/core/result/result.dart';

/// Memory in front of a persistent store, written through to both.
class LayeredCacheStore implements CacheStore {
  LayeredCacheStore({required this.memory, required this.persistent});

  final CacheStore memory;
  final CacheStore persistent;

  @override
  Future<Result<CacheEntry?>> read(String key) async {
    final fast = await memory.read(key);
    if (fast case Success<CacheEntry?>(:final data) when data != null) {
      return fast;
    }

    final slow = await persistent.read(key);
    if (slow case Success<CacheEntry?>(:final data) when data != null) {
      await memory.write(data); // warm memory for next time
    }
    return slow;
  }

  /// Memory is updated only after the database accepted the write.
  @override
  Future<Result<void>> write(CacheEntry entry) async {
    final result = await persistent.write(entry);
    if (result.isSuccess) await memory.write(entry);
    return result;
  }

  @override
  Future<Result<void>> delete(String key) async {
    await memory.delete(key);
    return persistent.delete(key);
  }

  @override
  Future<Result<void>> deleteByPrefix(String prefix) async {
    await memory.deleteByPrefix(prefix);
    return persistent.deleteByPrefix(prefix);
  }

  @override
  Future<Result<void>> deleteExpired() async {
    await memory.deleteExpired();
    return persistent.deleteExpired();
  }

  @override
  Future<Result<void>> prune({required int maxEntries}) async {
    await memory.prune(maxEntries: maxEntries);
    return persistent.prune(maxEntries: maxEntries);
  }
}