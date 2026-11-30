import 'package:pond/core/cache/cache_store.dart';
import 'package:pond/core/network/api_client.dart';
import 'package:pond/core/storage/app_database.dart';
import 'package:pond/core/storage/key_value_store.dart';
import 'package:pond/features/feed/platform/repositories/feed_repository.dart';
import 'package:pond/features/search/platform/datasource/persistence/recent_searches.dart';
import 'package:pond/features/search/platform/repositories/search_repository.dart';
import 'package:pond/features/shared/platform/repositories/app_settings.dart';
import 'package:ripple/ripple.dart';

/// Everything built once at startup. Only lib/app reads this; each
/// ViewModel receives just what it needs through its constructor.
class AppDependencies {
  const AppDependencies({
    required this.keyValueStore,
    required this.rippleStore,
    required this.database,
    required this.feedRepository,
    required this.searchRepository,
    required this.recentSearches,
    required this.cache,
    required this.settings,
    required this.hackerNewsClient,
    required this.algoliaClient,
  });

  final FeedRepository feedRepository;
  final SearchRepository searchRepository;

  /// Past searches, saved as a PersistedSignal. Disposed with the app.
  final RecentSearches recentSearches;

  final KeyValueStore keyValueStore;

  /// [keyValueStore] seen through ripple's Store, for PersistedSignals.
  final Store rippleStore;

  final AppDatabase database;
  final CacheStore cache;

  final AppSettings settings;

  /// The official Hacker News API (story ids and items).
  final ApiClient hackerNewsClient;

  /// The Algolia search API.
  final ApiClient algoliaClient;

}
