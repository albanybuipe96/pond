import 'package:flutter/material.dart';
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';

/// Icons for the shared enums, used by feed and settings alike.
abstract final class SharedIcons {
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
