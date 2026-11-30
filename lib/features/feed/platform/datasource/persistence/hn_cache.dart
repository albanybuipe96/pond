import 'dart:convert';

import 'package:pond/core/cache/cache_entry.dart';
import 'package:pond/core/cache/cache_store.dart';
import 'package:pond/core/cache/cached.dart';
import 'package:pond/core/result/result.dart';
import 'package:pond/features/feed/platform/models/hn_item_dto.dart';
import 'package:pond/features/shared/platform/models/feed_category.dart';

/// Encodes and decodes Hacker News data over the generic [CacheStore].
/// It owns key naming, TTLs and wire-format JSON. It makes no decisions
/// about when to refresh, which is the repository's job.
class HnCache {
  HnCache(
      this._store, {
        this.idsTtl = const Duration(minutes: 2),
        this.itemTtl = const Duration(minutes: 15),
        DateTime Function()? clock,
      }) : _now = clock ?? DateTime.now;

  static const _idsPrefix = 'hn:ids:';
  static const _itemPrefix = 'hn:item:';

  final CacheStore _store;
  final Duration idsTtl;
  final Duration itemTtl;
  final DateTime Function() _now;

  Future<Result<Cached<List<int>>?>> readIds(FeedCategory category) =>
      _read(_idsKey(category), (json) => (json as List).cast<int>());

  Future<Result<Cached<HnItemDto>?>> readItem(int id) =>
      _read(_itemKey(id), HnItemDto.fromJson);

  Future<Result<void>> writeIds(FeedCategory category, List<int> ids) =>
      _store.write(CacheEntry.create(
        key: _idsKey(category),
        payload: jsonEncode(ids),
        ttl: idsTtl,
        now: _now(),
      ));

  Future<Result<void>> writeItem(HnItemDto item) =>
      _store.write(CacheEntry.create(
        key: _itemKey(item.id),
        payload: jsonEncode(item.toJson()),
        ttl: itemTtl,
        now: _now(),
      ));

  Future<Result<void>> clearIds() => _store.deleteByPrefix(_idsPrefix);

  Future<Result<void>> clearItems() => _store.deleteByPrefix(_itemPrefix);

  static String _idsKey(FeedCategory c) => '$_idsPrefix${c.name}';

  static String _itemKey(int id) => '$_itemPrefix$id';

  Future<Result<Cached<T>?>> _read<T>(
      String key,
      T Function(Object? json) decode,
      ) async {
    final result = await _store.read(key);
    switch (result) {
      case Failure<CacheEntry?>(:final failure):
        return Failure(failure);
      case Success<CacheEntry?>(:final data):
        if (data == null) return Success(null);
        try {
          final value = decode(jsonDecode(data.payload));
          return Success(Cached(value, isFresh: data.isFresh(_now())));
        } catch (_) {
          // A corrupt or outdated payload is a miss, not an error. Drop it so
          // the next read refetches instead of failing the same way again.
          await _store.delete(key);
          return const Success(null);
        }
    }
  }
}