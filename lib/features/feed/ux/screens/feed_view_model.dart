import 'dart:async';

import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/core/result/result.dart';
import 'package:pond/features/feed/platform/models/feed_page.dart';
import 'package:pond/features/feed/platform/repositories/feed_repository.dart';
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';
import 'package:pond/features/shared/platform/repositories/app_settings.dart';
import 'package:ripple/ripple.dart';

/// What the list area should show. Refreshing and load-more are separate
/// signals, so a spinner never hides rows that are already on screen.
enum FeedStatus {
  /// First load, nothing to show yet.
  loading,

  /// There are rows to show (possibly stale).
  ready,

  /// A load failed and there is nothing to show.
  failed,
}

class FeedViewModel extends ViewModel {
  FeedViewModel({
    required FeedRepository repository,
    required AppSettings settings,
  })  : _repository = repository,
        _settings = settings {
    // Runs now (first load) and again whenever the category setting changes.
    effect(
      [_settings.feedCategory],
      () => unawaited(_onCategoryChanged()),
      immediate: true,
      label: 'feed.category',
    );
  }

  final FeedRepository _repository;
  final AppSettings _settings;

  // Ranked order, accumulated across pages. The UI reads [visibleStories].
  late final _stories = own(SignalList<Story>());
  late final _status = signal(FeedStatus.loading, label: 'feed.status');
  late final _isRefreshing = signal(false, label: 'feed.isRefreshing');
  late final _isLoadingMore = signal(false, label: 'feed.isLoadingMore');
  late final _hasMore = signal(false, label: 'feed.hasMore');
  late final _failure = signal<AppFailure?>(null, label: 'feed.failure');
  late final _failedCount = signal(0, label: 'feed.failedCount');

  ReadSignal<FeedStatus> get status => _status;

  /// A load that replaces the list is running (first load, refresh).
  ReadSignal<bool> get isRefreshing => _isRefreshing;

  ReadSignal<bool> get isLoadingMore => _isLoadingMore;

  ReadSignal<bool> get hasMore => _hasMore;

  /// The last failure: total (status failed), a refresh that failed behind
  /// stale rows, or a failed load-more. Cleared by the next success.
  ReadSignal<AppFailure?> get failure => _failure;

  /// Items on the current page that failed and had no cached copy.
  ReadSignal<int> get failedCount => _failedCount;

  /// The app-wide compact-rows setting, read by the tiles.
  ReadSignal<bool> get compactRows => _settings.compactRows;

  /// The app-wide category, shown in the header. Changing it is Settings' job.
  ReadSignal<FeedCategory> get category => _settings.feedCategory;

  ReadSignal<StorySort> get sort => _settings.storySort;

  /// Quick sort from the header menu. Only reorders loaded rows.
  void setSort(StorySort value) => _settings.storySort.value = value;

  /// [_stories] in the chosen sort. A stable sort, so equal keys stay in
  /// ranked order. Changing the sort never touches the network.
  late final ReadSignal<List<Story>> visibleStories = computed<List<Story>>(
    [_stories, _settings.storySort],
    () => _sorted(_stories.value, _settings.storySort.value),
    label: 'feed.visibleStories',
  );

  StreamSubscription<Result<FeedPage>>? _subscription;
  Completer<void>? _currentDone;
  bool _busy = false;
  int _nextPage = 0;

  /// Pull-to-refresh: keeps the rows on screen, refetches ids and items for
  /// page 0, and replaces the list when fresh data arrives. Completes when
  /// the load ends (also when a newer load cancelled it).
  Future<void> refresh() => _load(page: 0, base: 0, forceRefresh: true);

  /// Retry after a total failure, from the cache-first path.
  Future<void> retry() => _load(page: 0, base: 0);

  /// Infinite scroll. Ignored while any load is running or nothing is left.
  Future<void> loadMore() {
    if (_busy || !_hasMore.value) return Future<void>.value();
    return _load(page: _nextPage, base: _stories.length);
  }

  Future<void> _onCategoryChanged() {
    Batch.run(() {
      _stories.clear();
      _failure.value = null;
      _failedCount.value = 0;
      _hasMore.value = false;
      _status.value = FeedStatus.loading;
    });
    _nextPage = 0;
    return _load(page: 0, base: 0);
  }

  /// [base] is how many rows already belong to earlier pages. Each emission
  /// replaces everything after them, so the stale-then-fresh pair for one
  /// page never duplicates rows.
  Future<void> _load({
    required int page,
    required int base,
    bool forceRefresh = false,
  }) {
    _cancelCurrent();
    final done = Completer<void>();
    _currentDone = done;
    _busy = true;

    Batch.run(() {
      _isRefreshing.value = base == 0;
      _isLoadingMore.value = base > 0;
      if (base == 0 && _stories.isEmpty) _status.value = FeedStatus.loading;
    });

    _subscription = _repository
        .loadPage(
          _settings.feedCategory.value,
          page,
          forceRefresh: forceRefresh,
        )
        .listen(
          (result) => _onResult(result, page: page, base: base),
          onError: (Object error, StackTrace stackTrace) => _onResult(
            Failure<FeedPage>(UnknownFailure(
              'Unexpected error',
              cause: error,
              stackTrace: stackTrace,
            )),
            page: page,
            base: base,
          ),
          onDone: () {
            _busy = false;
            Batch.run(() {
              _isRefreshing.value = false;
              _isLoadingMore.value = false;
            });
            if (!done.isCompleted) done.complete();
          },
        );
    return done.future;
  }

  void _onResult(
    Result<FeedPage> result, {
    required int page,
    required int base,
  }) {
    Batch.run(() {
      switch (result) {
        case Failure<FeedPage>(failure: final error):
          _failure.value = error;
          if (_stories.isEmpty) _status.value = FeedStatus.failed;
        case Success<FeedPage>(data: final data):
          _stories.replace([..._stories.value.take(base), ...data.stories]);
          _nextPage = page + 1;
          _hasMore.value = data.hasMore;
          _failedCount.value = data.failedCount;
          _failure.value = data.refreshFailure;
          _status.value = FeedStatus.ready;
      }
    });
  }

  /// Newest wins: stop listening to the old load and release anyone awaiting
  /// it (a RefreshIndicator would hang otherwise).
  void _cancelCurrent() {
    _subscription?.cancel();
    _subscription = null;
    final pending = _currentDone;
    if (pending != null && !pending.isCompleted) pending.complete();
    _currentDone = null;
  }

  static List<Story> _sorted(List<Story> stories, StorySort sort) {
    final int Function(Story a, Story b)? compare = switch (sort) {
      StorySort.ranked => null,
      StorySort.score => (a, b) => b.score.compareTo(a.score),
      StorySort.comments => (a, b) => b.commentCount.compareTo(a.commentCount),
      StorySort.newest => (a, b) => b.postedAt.compareTo(a.postedAt),
    };
    if (compare == null) return List<Story>.of(stories);

    // List.sort is not stable, so ties fall back to the ranked position.
    final indexed = [for (var i = 0; i < stories.length; i++) (i, stories[i])];
    indexed.sort((a, b) {
      final c = compare(a.$2, b.$2);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
    return [for (final entry in indexed) entry.$2];
  }

  @override
  void dispose() {
    _cancelCurrent();
    super.dispose();
  }
}
