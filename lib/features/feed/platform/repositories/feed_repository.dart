import 'dart:math';

import 'package:pond/core/cache/cached.dart';
import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/core/result/result.dart';
import 'package:pond/features/feed/platform/datasource/api/hacker_news_api.dart';
import 'package:pond/features/feed/platform/datasource/persistence/hn_cache.dart';
import 'package:pond/features/feed/platform/models/feed_page.dart';
import 'package:pond/features/feed/platform/models/hn_item_dto.dart';
import 'package:pond/features/feed/platform/models/hn_item_mapper.dart';
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story.dart';

/// Decides when to use the cache and when to hit the network.
///
/// [loadPage] emits one or two snapshots:
///  - cached data first, if any (marked stale unless everything is fresh);
///  - then fresh data, unless the cache was already fresh.
/// A Failure is only emitted when there is nothing to show. If a refresh
/// fails after a snapshot was shown, the page is re-emitted carrying
/// [FeedPage.refreshFailure] instead.
class FeedRepository {
  FeedRepository({
    required HackerNewsApi api,
    required HnCache cache,
    this.pageSize = 30,
    this.concurrency = 8,
  })  : _api = api,
        _cache = cache;

  final HackerNewsApi _api;
  final HnCache _cache;
  final int pageSize;
  final int concurrency;

  Stream<Result<FeedPage>> loadPage(
      FeedCategory category,
      int page, {
        bool forceRefresh = false,
      }) async* {
    // Phase 1: whatever the cache has. Cache trouble counts as a miss.
    final cachedIds = (await _cache.readIds(category)).dataOrNull;

    FeedPage? shown;
    if (cachedIds != null && !forceRefresh) {
      final pageIds = _slice(cachedIds.value, page);
      final cached = await _readCachedItems(pageIds);
      final stories = _toStories(pageIds, _values(cached));
      if (stories.isNotEmpty || pageIds.isEmpty) {
        shown = FeedPage(
          stories: stories,
          isFresh: cachedIds.isFresh &&
              pageIds.every((id) => cached[id]?.isFresh ?? false),
          hasMore: _hasMore(cachedIds.value, page),
        );
        yield Success(shown);
        if (shown.isFresh) return;
      }
    }

    // Phase 2: network. Ids first, unless the cached list is still fresh.
    final List<int> ids;
    if (cachedIds != null && cachedIds.isFresh && !forceRefresh) {
      ids = cachedIds.value;
    } else {
      final fetched = await _api.fetchStoryIds(category);
      switch (fetched) {
        case Failure<List<int>>(:final failure):
          yield shown == null
              ? Failure<FeedPage>(failure)
              : Success(shown.withRefreshFailure(failure));
          return;
        case Success<List<int>>(:final data):
          ids = data;
          await _cache.writeIds(category, data);
      }
    }

    // Items: fetch only what is missing or stale, at most [concurrency] at once.
    final pageIds = _slice(ids, page);
    final cached = await _readCachedItems(pageIds);
    final toFetch = [
      for (final id in pageIds)
        if (forceRefresh || !(cached[id]?.isFresh ?? false)) id,
    ];
    final fetched = await _fetchAll(toFetch);

    final dtos = _values(cached); // stale copies are the fallback
    var failed = 0;
    AppFailure? firstFailure;
    for (var i = 0; i < toFetch.length; i++) {
      final id = toFetch[i];
      switch (fetched[i]) {
        case Success<HnItemDto?>(:final data):
          if (data == null) {
            dtos.remove(id); // deleted upstream
          } else {
            dtos[id] = data;
            await _cache.writeItem(data);
          }
        case Failure<HnItemDto?>(:final failure):
          firstFailure ??= failure;
          if (!dtos.containsKey(id)) failed++;
      }
    }

    final stories = _toStories(pageIds, dtos);
    if (stories.isEmpty && firstFailure != null) {
      yield shown == null
          ? Failure<FeedPage>(firstFailure)
          : Success(shown.withRefreshFailure(firstFailure));
      return;
    }

    yield Success(FeedPage(
      stories: stories,
      isFresh: firstFailure == null,
      hasMore: _hasMore(ids, page),
      failedCount: failed,
      refreshFailure: firstFailure,
    ));
  }

  List<int> _slice(List<int> ids, int page) {
    final start = page * pageSize;
    if (start >= ids.length) return const [];
    return ids.sublist(start, min(start + pageSize, ids.length));
  }

  bool _hasMore(List<int> ids, int page) => (page + 1) * pageSize < ids.length;

  Future<Map<int, Cached<HnItemDto>>> _readCachedItems(List<int> ids) async {
    final out = <int, Cached<HnItemDto>>{};
    for (final id in ids) {
      final hit = (await _cache.readItem(id)).dataOrNull;
      if (hit != null) out[id] = hit;
    }
    return out;
  }

  Map<int, HnItemDto> _values(Map<int, Cached<HnItemDto>> cached) => {
    for (final e in cached.entries) e.key: e.value.value,
  };

  /// Keeps input order, running up to [concurrency] requests at a time.
  Future<List<Result<HnItemDto?>>> _fetchAll(List<int> ids) async {
    final results = List<Result<HnItemDto?>?>.filled(ids.length, null);
    var next = 0;
    Future<void> worker() async {
      while (next < ids.length) {
        final i = next++; // no await between check and increment
        results[i] = await _api.fetchItem(ids[i]);
      }
    }

    await Future.wait([
      for (var w = 0; w < min(concurrency, ids.length); w++) worker(),
    ]);
    return results.cast<Result<HnItemDto?>>();
  }

  /// Ranked order from [ids]; deleted, dead or unmappable items are skipped.
  List<Story> _toStories(List<int> ids, Map<int, HnItemDto> dtos) => [
    for (final id in ids)
      if (dtos[id]?.toStory() case final story?) story,
  ];
}