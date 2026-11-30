import 'package:pond/features/search/platform/datasource/persistence/search_cache.dart';
import 'package:ripple/ripple.dart';

/// The last few searches that returned results, newest first.
class RecentSearches {
  RecentSearches({
    required Store store,
    void Function(Object error, StackTrace stackTrace)? onError,
  }) : items = PersistedSignal<List<String>>.withCodec(
          store: store,
          key: _key,
          initial: const [],
          codec: Codecs.json<List<String>>(
            (json) => (json as List).cast<String>(),
            (value) => value,
          ),
          debounce: Duration.zero,
          onError: onError,
          label: _key,
        );

  static const _key = 'search.recent';
  static const maxItems = 10;

  final PersistedSignal<List<String>> items;

  /// Completes when the stored list has been read and applied.
  Future<void> get ready => items.ready;

  /// Moves [query] to the top, dropping any earlier copy.
  void add(String query) {
    final text = query.trim();
    if (text.isEmpty) return;
    final key = SearchCache.normalize(text);
    items.value = [
      text,
      ...items.value.where((q) => SearchCache.normalize(q) != key),
    ].take(maxItems).toList(growable: false);
  }

  void remove(String query) {
    final key = SearchCache.normalize(query);
    items.value = items.value
        .where((q) => SearchCache.normalize(q) != key)
        .toList(growable: false);
  }

  void clear() => items.value = const [];

  void dispose() => items.dispose();
}
