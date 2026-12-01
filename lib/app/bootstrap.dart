import 'package:flutter/foundation.dart';
import 'package:pond/app/app_dependencies.dart';
import 'package:pond/core/cache/cache_migration.dart';
import 'package:pond/core/cache/db_cache_store.dart';
import 'package:pond/core/cache/layered_cache_store.dart';
import 'package:pond/core/cache/memory_cache_store.dart';
import 'package:pond/core/config/app_config.dart';
import 'package:pond/core/network/api_client.dart';
import 'package:pond/core/network/api_config.dart';
import 'package:pond/core/result/result.dart';
import 'package:pond/core/storage/app_database.dart';
import 'package:pond/core/storage/key_value_store_adapter.dart';
import 'package:pond/core/storage/prefs_key_value_store.dart';
import 'package:pond/features/feed/platform/datasource/api/hacker_news_api.dart';
import 'package:pond/features/feed/platform/datasource/persistence/hn_cache.dart';
import 'package:pond/features/feed/platform/repositories/feed_repository.dart';
import 'package:pond/features/saved/platform/datasource/persistence/saved_migration.dart';
import 'package:pond/features/search/platform/datasource/api/algolia_api.dart';
import 'package:pond/features/search/platform/datasource/persistence/recent_searches.dart';
import 'package:pond/features/search/platform/datasource/persistence/search_cache.dart';
import 'package:pond/features/search/platform/repositories/search_repository.dart';
import 'package:pond/features/shared/platform/repositories/app_settings.dart';
import 'package:ripple/ripple.dart';

/// Builds everything the app needs before the first frame. Failures come
/// back as a Result so the caller can show an error screen with a retry.
Future<Result<AppDependencies>> bootstrap() async {
  Ripple.observer = const ColorObserver(); // release builds ignore it

  final PrefsKeyValueStore prefs;
  switch (await PrefsKeyValueStore.create()) {
    case Success<PrefsKeyValueStore>(:final data):
      prefs = data;
    case Failure<PrefsKeyValueStore>(:final failure):
      return Failure<AppDependencies>(failure);
  }

  final AppDatabase database;
  switch (await AppDatabase.open(
    name: AppConfig.databaseName,
    migrations: [
      cacheMigration,
      // Feature migrations are added here, starting at version 2.
      savedMigration,
    ],
  )) {
    case Success<AppDatabase>(:final data):
      database = data;
    case Failure<AppDatabase>(:final failure):
      return Failure<AppDependencies>(failure);
  }

  final cache = LayeredCacheStore(
    memory: MemoryCacheStore(maxEntries: AppConfig.cacheMemoryEntries),
    persistent: DbCacheStore(database),
  );

  // Housekeeping only: a failed prune must not stop the app from starting.
  await cache.prune(maxEntries: AppConfig.cacheMaxEntries);

  final rippleStore = KeyValueStoreAdapter(prefs);

  final settings = AppSettings(
    store: rippleStore,
    onError: (error, stackTrace) => debugPrint('settings error: $error'),
  );

  await settings.ready; // stored values are applied before the first frame

  final recentSearches = RecentSearches(
    store: rippleStore,
    onError: (error, stackTrace) => debugPrint('recent searches error: $error'),
  );
  await recentSearches.ready;

  final LogCallback? log = kDebugMode ? debugPrint : null;
  ApiClient clientFor(Uri baseUrl) {
    return ApiClient(
      config: ApiConfig(
        baseUrl: baseUrl,
        timeout: AppConfig.requestTimeout,
      ),
      log: log,
    );
  }

  final hackerNewsClient = clientFor(AppConfig.hackerNewsBaseUrl);
  final algoliaClient = clientFor(AppConfig.hnAlgoliaBaseUrl);

  return Success<AppDependencies>(
    AppDependencies(
      keyValueStore: prefs,
      rippleStore: KeyValueStoreAdapter(prefs),
      database: database,
      settings: settings,
      cache: cache,
      feedRepository: FeedRepository(
        api: HackerNewsApi(hackerNewsClient),
        cache: HnCache(cache),
      ),
      searchRepository: SearchRepository(
        api: AlgoliaApi(algoliaClient),
        cache: SearchCache(cache),
      ),
      recentSearches: recentSearches,
      hackerNewsClient: hackerNewsClient,
      algoliaClient: algoliaClient,
    ),
  );
}
