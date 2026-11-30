import 'package:pond/features/feed/platform/models/hn_item_dto.dart';
import 'package:pond/features/shared/platform/models/story.dart';

extension HnItemToStory on HnItemDto {
  /// The [Story] for this item, or null when it cannot be shown: deleted or
  /// dead items, comments and poll options, and items missing a title,
  /// author or time.
  Story? toStory() {
    if (deleted || dead) return null;

    final storyType = switch (type) {
      'story' => StoryType.story,
      'job' => StoryType.job,
      'poll' => StoryType.poll,
      _ => null,
    };
    final title = this.title;
    final author = by;
    final time = this.time;
    if (storyType == null || title == null || author == null || time == null) {
      return null;
    }

    return Story(
      id: id,
      title: title,
      author: author,
      score: score ?? 0,
      commentCount: descendants ?? 0,
      postedAt: DateTime.fromMillisecondsSinceEpoch(time * 1000, isUtc: true),
      url: url,
      text: text,
      type: storyType,
    );
  }
}