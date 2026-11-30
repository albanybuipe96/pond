import 'package:flutter/material.dart';
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';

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

  static IconData feedCategory(FeedCategory category) => switch (category) {
        FeedCategory.top => Icons.local_fire_department_outlined,
        FeedCategory.newest => Icons.fiber_new_outlined,
        FeedCategory.best => Icons.emoji_events_outlined,
        FeedCategory.ask => Icons.help_outline,
        FeedCategory.show => Icons.rocket_launch_outlined,
        FeedCategory.jobs => Icons.work_outline,
      };

  static IconData storySort(StorySort sort) => switch (sort) {
        StorySort.ranked => Icons.format_list_numbered,
        StorySort.score => Icons.trending_up,
        StorySort.comments => Icons.chat_bubble_outline,
        StorySort.newest => Icons.schedule,
      };
}
