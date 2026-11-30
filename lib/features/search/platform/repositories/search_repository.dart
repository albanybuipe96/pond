import 'package:pond/core/result/result.dart';
import 'package:pond/features/search/platform/datasource/api/algolia_api.dart';
import 'package:pond/features/search/platform/datasource/persistence/search_cache.dart';
import 'package:pond/features/search/platform/models/algolia_mapper.dart';
import 'package:pond/features/search/platform/models/algolia_search_dto.dart';
import 'package:pond/features/search/platform/models/search_order.dart';
import 'package:pond/features/search/platform/models/search_page.dart';

/// Decides when to use the cache and when to hit Algolia.
///
/// [search] emits one or two snapshots: a cached page first (stale unless
/// still within its TTL), then a fresh one unless the cache was fresh.
/// A Failure is only emitted when there is nothing to show.
class SearchRepository {
  SearchRepository({
    required AlgoliaApi api,
    required SearchCache cache,
    this.pageSize = AlgoliaApi.defaultHitsPerPage,
  })  : _api = api,
        _cache = cache;

  final AlgoliaApi _api;
  final SearchCache _cache;

  /// Part of every cached page's identity, so keep it constant per install.
  final int pageSize;

  Stream<Result<SearchPage>> search(
    String query,
    SearchOrder order,
    int page, {
    bool forceRefresh = false,
  }) async* {
    final text = query.trim();
    if (text.isEmpty) {
      yield const Success(SearchPage.empty);
      return;
    }

    SearchPage? shown;
    if (!forceRefresh) {
      final cached = (await _cache.read(
        query: text,
        order: order,
        page: page,
      ))
          .dataOrNull;
      if (cached != null) {
        shown = _toPage(cached.value, isFresh: cached.isFresh);
        yield Success(shown);
        if (cached.isFresh) return;
      }
    }

    final fetched = await _api.search(
      query: text,
      order: order,
      page: page,
      hitsPerPage: pageSize,
    );
    switch (fetched) {
      case Failure<AlgoliaSearchDto>(:final failure):
        yield shown == null
            ? Failure<SearchPage>(failure)
            : Success(shown.withRefreshFailure(failure));
      case Success<AlgoliaSearchDto>(:final data):
        await _cache.write(query: text, order: order, page: page, dto: data);
        yield Success(_toPage(data, isFresh: true));
    }
  }

  static SearchPage _toPage(AlgoliaSearchDto dto, {required bool isFresh}) =>
      SearchPage(
        stories: dto.toStories(),
        page: dto.page,
        totalHits: dto.nbHits,
        isFresh: isFresh,
        hasMore: dto.hasMore,
      );
}
