import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';

/// Display names for the shared enums, so feed and settings agree without
/// depending on each other.
abstract final class SharedLabels {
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
