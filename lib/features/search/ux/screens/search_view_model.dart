import 'dart:async';

import 'package:flutter/widgets.dart' show TextEditingController;
import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/core/result/result.dart';
import 'package:pond/features/search/platform/datasource/persistence/recent_searches.dart';
import 'package:pond/features/search/platform/models/search_order.dart';
import 'package:pond/features/search/platform/models/search_page.dart';
import 'package:pond/features/search/platform/repositories/search_repository.dart';
import 'package:pond/features/shared/platform/models/story.dart';
import 'package:pond/features/shared/platform/repositories/app_settings.dart';
import 'package:ripple/ripple.dart';

/// What the results area should show.
enum SearchStatus {
  /// The box is blank: show recent searches.
  idle,

  /// A new search is running and there are no rows yet.
  loading,

  /// A search finished. Zero rows means "no results".
  ready,

  /// A search failed and there is nothing to show.
  failed,
}

class SearchViewModel extends ViewModel {
  SearchViewModel({
    required SearchRepository repository,
    required RecentSearches recentSearches,
    required AppSettings settings,
    this.debounce = const Duration(milliseconds: 400),
  })  : _repository = repository,
        _recentSearches = recentSearches,
        _settings = settings {
    // Typing (or setting the text) restarts the debounce.
    effect([_query], _onQueryChanged, label: 'search.query');
  }

  final SearchRepository _repository;
  final RecentSearches _recentSearches;
  final AppSettings _settings;

  /// How long typing must pause before a search starts.
  final Duration debounce;

  // A TextSignal is also the TextField's controller, so typing, the clear
  // button and tapping a recent search all go through one value.
  late final _query = own(TextSignal('', 'search.query'));
  late final _searched = signal('', label: 'search.searched');
  late final _order = signal(SearchOrder.relevance, label: 'search.order');
  late final _status = signal(SearchStatus.idle, label: 'search.status');
  late final _stories = own(SignalList<Story>());
  late final _totalHits = signal(0, label: 'search.totalHits');
  late final _hasMore = signal(false, label: 'search.hasMore');
  late final _isLoadingMore = signal(false, label: 'search.isLoadingMore');
  late final _failure = signal<AppFailure?>(null, label: 'search.failure');

  /// The text in the box, updated on every keystroke.
  ReadSignal<String> get query => _query;

  /// The controller for the search box.
  TextEditingController get queryController => _query.controller;

  /// The query whose results are on screen. Differs from [query] while
  /// typing, until the debounce fires.
  ReadSignal<String> get searched => _searched;

  ReadSignal<SearchOrder> get order => _order;

  ReadSignal<SearchStatus> get status => _status;

  /// Matches in the chosen order, accumulated across pages.
  ReadSignal<List<Story>> get stories => _stories;

  /// Algolia's match count for the current search.
  ReadSignal<int> get totalHits => _totalHits;

  ReadSignal<bool> get hasMore => _hasMore;

  ReadSignal<bool> get isLoadingMore => _isLoadingMore;

  /// The last failure: total (status failed), a stale page whose refresh
  /// failed, or a failed load-more. Cleared by the next success.
  ReadSignal<AppFailure?> get failure => _failure;

  /// Past searches that returned results, newest first.
  ReadSignal<List<String>> get recent => _recentSearches.items;

  /// The app-wide compact-rows setting, read by the tiles.
  ReadSignal<bool> get compactRows => _settings.compactRows;

  Timer? _debounceTimer;
  StreamSubscription<Result<SearchPage>>? _subscription;
  String get _activeQuery => _searched.value;
  bool _busy = false;
  int _nextPage = 0;

  void _onQueryChanged() {
    _debounceTimer?.cancel();
    final trimmed = _query.value.trim();
    if (trimmed.isEmpty) {
      _reset();
      return;
    }
    // Same search as the one on screen (a trailing space, say): do nothing.
    if (trimmed == _activeQuery && _status.value != SearchStatus.failed) return;
    _debounceTimer = Timer(debounce, _startSearch);
  }

  /// Search now, skipping the pause (keyboard submit).
  void submit() {
    _debounceTimer?.cancel();
    if (_query.value.trim().isEmpty) {
      _reset();
      return;
    }
    _startSearch();
  }

  /// Tapping a recent search: fills the box and searches at once.
  void selectRecent(String text) {
    _query.value = text;
    submit();
  }

  /// Relevance or newest. Reruns the current search if there is one.
  void setOrder(SearchOrder value) {
    if (_order.value == value) return;
    _order.value = value;
    if (_activeQuery.isNotEmpty) _startSearch();
  }

  /// Retry after a total failure.
  void retry() => submit();

  /// Infinite scroll. Ignored while any load is running or nothing is left.
  void loadMore() {
    if (_busy || !_hasMore.value || _activeQuery.isEmpty) return;
    _load(page: _nextPage, base: _stories.length);
  }

  void removeRecent(String text) => _recentSearches.remove(text);

  void clearRecent() => _recentSearches.clear();

  /// The clear button in the box.
  void clearQuery() => _query.value = '';

  void _startSearch() {
    final text = _query.value.trim();
    if (text.isEmpty) return;
    _searched.value = text;
    _nextPage = 0;
    // Rows from another query or order would be misleading under this one.
    Batch.run(() {
      _stories.clear();
      _failure.value = null;
      _hasMore.value = false;
      _totalHits.value = 0;
      _status.value = SearchStatus.loading;
    });
    _load(page: 0, base: 0);
  }

  void _reset() {
    _cancelCurrent();
    _searched.value = '';
    _nextPage = 0;
    Batch.run(() {
      _stories.clear();
      _failure.value = null;
      _hasMore.value = false;
      _isLoadingMore.value = false;
      _totalHits.value = 0;
      _status.value = SearchStatus.idle;
    });
  }

  /// [base] is how many rows already belong to earlier pages. Each emission
  /// replaces everything after them, so the stale-then-fresh pair for one
  /// page never duplicates rows.
  void _load({required int page, required int base}) {
    _cancelCurrent();
    _busy = true;
    _isLoadingMore.value = base > 0;

    _subscription = _repository
        .search(_activeQuery, _order.value, page)
        .listen(
          (result) => _onResult(result, page: page, base: base),
          onError: (Object error, StackTrace stackTrace) => _onResult(
            Failure<SearchPage>(UnknownFailure(
              'Unexpected error',
              cause: error,
              stackTrace: stackTrace,
            )),
            page: page,
            base: base,
          ),
          onDone: () {
            _busy = false;
            _isLoadingMore.value = false;
          },
        );
  }

  void _onResult(
    Result<SearchPage> result, {
    required int page,
    required int base,
  }) {
    Batch.run(() {
      switch (result) {
        case Failure<SearchPage>(failure: final error):
          _failure.value = error;
          if (_stories.isEmpty) _status.value = SearchStatus.failed;
        case Success<SearchPage>(data: final data):
          _stories.replace([..._stories.value.take(base), ...data.stories]);
          _nextPage = page + 1;
          _hasMore.value = data.hasMore;
          _totalHits.value = data.totalHits;
          _failure.value = data.refreshFailure;
          _status.value = SearchStatus.ready;
          // A search counts once it has found something.
          if (page == 0 && data.stories.isNotEmpty) {
            _recentSearches.add(_activeQuery);
          }
      }
    });
  }

  /// Newest wins: stop listening to the old search.
  void _cancelCurrent() {
    _subscription?.cancel();
    _subscription = null;
    _busy = false;
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _cancelCurrent();
    super.dispose();
  }
}
