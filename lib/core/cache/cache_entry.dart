class CacheEntry {
  const CacheEntry({
    required this.key,
    required this.payload,
    required this.fetchedAt,
    required this.expiresAt,
  });

  /// Builds an entry that expires [ttl] after [now] (default: the current time).
  factory CacheEntry.create({
    required String key,
    required String payload,
    required Duration ttl,
    DateTime? now,
  }) {
    final fetchedAt = now ?? DateTime.now();
    return CacheEntry(
      key: key,
      payload: payload,
      fetchedAt: fetchedAt,
      expiresAt: fetchedAt.add(ttl),
    );
  }

  final String key;

  /// Text, normally JSON. Repositories encode and decode it themselves.
  final String payload;
  final DateTime fetchedAt;
  final DateTime expiresAt;

  bool isFresh(DateTime now) => now.isBefore(expiresAt);
}