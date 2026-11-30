import 'package:flutter/material.dart';
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';
import 'package:pond/features/shared/ux/resources/icons.dart';

abstract final class SettingsIcons {
  static const appearance = Icons.palette_outlined;
  static const theme = Icons.brightness_6_outlined;
  static const compactRows = Icons.view_agenda_outlined;
  static const feed = Icons.dynamic_feed_outlined;
  static const category = Icons.category_outlined;
  static const sort = Icons.sort;
  static const reset = Icons.restart_alt;

  static IconData themeMode(ThemeMode mode) => switch (mode) {
        ThemeMode.system => Icons.brightness_auto_outlined,
        ThemeMode.light => Icons.light_mode_outlined,
        ThemeMode.dark => Icons.dark_mode_outlined,
      };

  static IconData feedCategory(FeedCategory category) =>
      SharedIcons.feedCategory(category);

  static IconData storySort(StorySort sort) => SharedIcons.storySort(sort);
}
