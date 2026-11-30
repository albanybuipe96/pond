import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/features/shared/platform/models/story.dart';

/// One page of the feed, as the ViewModel sees it.
class FeedPage {
  const FeedPage({
    required this.stories,
    required this.isFresh,
    required this.hasMore,
    this.failedCount = 0,
    this.refreshFailure,
  });

  final List<Story> stories;

  /// False while showing cached data that is past its TTL, or when some
  /// items could not be refreshed.
  final bool isFresh;
  final bool hasMore;

  /// Items that failed to load and had no cached copy to fall back on.
  final int failedCount;

  /// Set when a refresh failed. [stories] then holds the best data we had.
  final AppFailure? refreshFailure;

  FeedPage withRefreshFailure(AppFailure failure) => FeedPage(
    stories: stories,
    isFresh: false,
    hasMore: hasMore,
    failedCount: failedCount,
    refreshFailure: failure,
  );
}