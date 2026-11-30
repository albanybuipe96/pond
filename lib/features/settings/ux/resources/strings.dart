import 'package:flutter/material.dart' show ThemeMode;
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';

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

  static String feedCategory(FeedCategory category) => switch (category) {
        FeedCategory.top => 'Top',
        FeedCategory.newest => 'New',
        FeedCategory.best => 'Best',
        FeedCategory.ask => 'Ask',
        FeedCategory.show => 'Show',
        FeedCategory.jobs => 'Jobs',
      };

  static String storySort(StorySort sort) => switch (sort) {
        StorySort.ranked => 'Ranked',
        StorySort.score => 'Score',
        StorySort.comments => 'Comments',
        StorySort.newest => 'Newest',
      };
}
