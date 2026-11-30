import 'dart:convert';

import 'package:pond/core/cache/cache_entry.dart';
import 'package:pond/core/cache/cache_store.dart';
import 'package:pond/core/cache/cached.dart';
import 'package:pond/core/result/result.dart';
import 'package:pond/features/search/platform/models/algolia_search_dto.dart';
import 'package:pond/features/search/platform/models/search_order.dart';

/// Encodes and decodes Algolia search pages over the generic [CacheStore].
/// It owns key naming, the TTL and wire-format JSON. Deciding when to
/// refresh is the repository's job.
class SearchCache {
  SearchCache(
    this._store, {
    this.ttl = const Duration(minutes: 5),
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  static const _prefix = 'search:';

  final CacheStore _store;
  final Duration ttl;
  final DateTime Function() _now;

  Future<Result<Cached<AlgoliaSearchDto>?>> read({
    required String query,
    required SearchOrder order,
    required int page,
  }) async {
    final key = _key(query, order, page);
    final result = await _store.read(key);
    switch (result) {
      case Failure<CacheEntry?>(:final failure):
        return Failure(failure);
      case Success<CacheEntry?>(:final data):
        if (data == null) return const Success(null);
        try {
          final dto = AlgoliaSearchDto.fromJson(jsonDecode(data.payload));
          return Success(Cached(dto, isFresh: data.isFresh(_now())));
        } catch (_) {
          // A corrupt or outdated payload is a miss; drop it so the next
          // read refetches instead of failing the same way again.
          await _store.delete(key);
          return const Success(null);
        }
    }
  }

  Future<Result<void>> write({
    required String query,
    required SearchOrder order,
    required int page,
    required AlgoliaSearchDto dto,
  }) =>
      _store.write(CacheEntry.create(
        key: _key(query, order, page),
        payload: jsonEncode(dto.toJson()),
        ttl: ttl,
        now: _now(),
      ));

  Future<Result<void>> clear() => _store.deleteByPrefix(_prefix);

  static String _key(String query, SearchOrder order, int page) =>
      '$_prefix${order.name}:$page:${normalize(query)}';

  /// The form of a query used for keys and for recent-search dedupe.
  static String normalize(String query) => query.trim().toLowerCase();
}
