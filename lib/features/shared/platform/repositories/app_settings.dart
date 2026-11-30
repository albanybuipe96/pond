import 'package:flutter/material.dart' show ThemeMode;
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';
import 'package:ripple/ripple.dart';

/// App-wide preferences, each a PersistedSignal. Built once at startup and
/// passed to whatever needs it; SettingsViewModel edits the values.
class AppSettings {
  AppSettings({
    required Store store,
    void Function(Object error, StackTrace stackTrace)? onError,
  })  : themeMode = _setting(
          store: store,
          key: 'settings.theme_mode',
          initial: defaultThemeMode,
          codec: Codecs.enumName(ThemeMode.values),
          onError: onError,
        ),
        feedCategory = _setting(
          store: store,
          key: 'settings.feed_category',
          initial: defaultFeedCategory,
          codec: Codecs.enumName(FeedCategory.values),
          onError: onError,
        ),
        storySort = _setting(
          store: store,
          key: 'settings.story_sort',
          initial: defaultStorySort,
          codec: Codecs.enumName(StorySort.values),
          onError: onError,
        ),
        compactRows = _setting(
          store: store,
          key: 'settings.compact_rows',
          initial: defaultCompactRows,
          codec: Codecs.boolean,
          onError: onError,
        );

  final PersistedSignal<ThemeMode> themeMode;
  final PersistedSignal<FeedCategory> feedCategory;
  final PersistedSignal<StorySort> storySort;
  final PersistedSignal<bool> compactRows;

  /// Completes when every stored value has been read and applied.
  Future<void> get ready => Future.wait([
        themeMode.ready,
        feedCategory.ready,
        storySort.ready,
        compactRows.ready,
      ]);

  void dispose() {
    themeMode.dispose();
    feedCategory.dispose();
    storySort.dispose();
    compactRows.dispose();
  }

  /// Settings change on a tap, so every change is saved at once.
  static PersistedSignal<T> _setting<T>({
    required Store store,
    required String key,
    required T initial,
    required TextCodec<T> codec,
    void Function(Object error, StackTrace stackTrace)? onError,
  }) =>
      PersistedSignal<T>.withCodec(
        store: store,
        key: key,
        initial: initial,
        codec: codec,
        debounce: Duration.zero,
        onError: onError,
        label: key,
      );

  static const defaultThemeMode = ThemeMode.system;
  static const defaultFeedCategory = FeedCategory.top;
  static const defaultStorySort = StorySort.ranked;
  static const defaultCompactRows = false;
}
