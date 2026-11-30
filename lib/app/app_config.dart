/// App-wide constants. Nothing here knows about a feature's internals.
abstract final class AppConfig {
  // Written from memory; confirm both when the datasources are built.
  static final Uri hackerNewsBaseUrl =
  Uri.parse('https://hacker-news.firebaseio.com/v0');
  static final Uri hnAlgoliaBaseUrl =
  Uri.parse('https://hn.algolia.com/api/v1');

  static const requestTimeout = Duration(seconds: 10);

  static const databaseName = 'pond.db';

  /// Rows kept in the database cache after startup pruning.
  static const cacheMaxEntries = 2000;

  /// Entries kept in the in-memory LRU layer.
  static const cacheMemoryEntries = 500;
}