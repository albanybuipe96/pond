import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/features/shared/platform/models/story.dart';

/// One page of search results, as the ViewModel sees it.
class SearchPage {
  const SearchPage({
    required this.stories,
    required this.page,
    required this.totalHits,
    required this.isFresh,
    required this.hasMore,
    this.refreshFailure,
  });

  /// What a blank query yields: nothing, and nothing more to load.
  static const empty = SearchPage(
    stories: [],
    page: 0,
    totalHits: 0,
    isFresh: true,
    hasMore: false,
  );

  final List<Story> stories;
  final int page;

  /// Algolia's match count. Only the first 1,000 can be paged to.
  final int totalHits;

  /// False while showing a cached page that is past its TTL.
  final bool isFresh;
  final bool hasMore;

  /// Set when a refresh failed. [stories] then holds the stale page.
  final AppFailure? refreshFailure;

  SearchPage withRefreshFailure(AppFailure failure) => SearchPage(
        stories: stories,
        page: page,
        totalHits: totalHits,
        isFresh: false,
        hasMore: hasMore,
        refreshFailure: failure,
      );
}
