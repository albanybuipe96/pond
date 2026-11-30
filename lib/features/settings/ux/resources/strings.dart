import 'package:flutter/material.dart' show ThemeMode;
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';
import 'package:pond/features/shared/ux/resources/labels.dart';

abstract final class SettingsStrings {
  static const title = 'Settings';
  static const appearance = 'Appearance';
  static const theme = 'Theme';
  static const compactRows = 'Compact rows';
  static const compactRowsHint = 'Fit more stories on screen';
  static const feed = 'Feed';
  static const category = 'Category';
  static const sort = 'Sort by';
  static const reset = 'Reset to defaults';

  static String themeMode(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'System',
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
      };

  static String feedCategory(FeedCategory category) =>
      SharedLabels.feedCategory(category);

  static String storySort(StorySort sort) => SharedLabels.storySort(sort);
}
