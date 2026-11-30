/// How Algolia orders matches.
enum SearchOrder {
  /// Best match first (`/search`).
  relevance,

  /// Most recent first (`/search_by_date`).
  newest,
}
