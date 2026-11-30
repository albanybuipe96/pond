import 'package:flutter/material.dart' show ThemeMode;
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';
import 'package:pond/features/shared/platform/repositories/app_settings.dart';
import 'package:ripple/ripple.dart';

/// Edits the app-wide settings. It does not own them: AppSettings lives for
/// the whole app, so nothing here disposes it.
class SettingsViewModel extends ViewModel {
  SettingsViewModel(this._settings);

  final AppSettings _settings;

  ReadSignal<ThemeMode> get themeMode => _settings.themeMode;

  ReadSignal<FeedCategory> get feedCategory => _settings.feedCategory;

  ReadSignal<StorySort> get storySort => _settings.storySort;

  ReadSignal<bool> get compactRows => _settings.compactRows;

  /// True while any setting differs from its default.
  late final ReadSignal<bool> canReset = own(
    Computed<bool>(
      [
        _settings.themeMode,
        _settings.feedCategory,
        _settings.storySort,
        _settings.compactRows,
      ],
      () =>
          _settings.themeMode.value != AppSettings.defaultThemeMode ||
          _settings.feedCategory.value != AppSettings.defaultFeedCategory ||
          _settings.storySort.value != AppSettings.defaultStorySort ||
          _settings.compactRows.value != AppSettings.defaultCompactRows,
      label: 'settings.canReset',
    ),
  );

  void setThemeMode(ThemeMode mode) => _settings.themeMode.value = mode;

  void setFeedCategory(FeedCategory category) =>
      _settings.feedCategory.value = category;

  void setStorySort(StorySort sort) => _settings.storySort.value = sort;

  void setCompactRows(bool compact) => _settings.compactRows.value = compact;

  /// One batch: each setting notifies, and is saved, at most once.
  void resetToDefaults() => Batch.run(() {
        _settings.themeMode.value = AppSettings.defaultThemeMode;
        _settings.feedCategory.value = AppSettings.defaultFeedCategory;
        _settings.storySort.value = AppSettings.defaultStorySort;
        _settings.compactRows.value = AppSettings.defaultCompactRows;
      });
}
