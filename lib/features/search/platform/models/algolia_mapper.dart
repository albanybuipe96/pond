import 'package:pond/features/search/platform/models/algolia_hit_dto.dart';
import 'package:pond/features/search/platform/models/algolia_search_dto.dart';
import 'package:pond/features/shared/platform/models/story.dart';

extension AlgoliaHitToStory on AlgoliaHitDto {
  /// The [Story] for this hit, or null when it cannot be shown: comments,
  /// and hits missing an id, title, author or time.
  Story? toStory() {
    if (tags.contains('comment')) return null;

    final id = int.tryParse(objectId);
    final title = this.title;
    final author = this.author;
    final created = createdAtI;
    if (id == null ||
        title == null ||
        title.isEmpty ||
        author == null ||
        created == null) {
      return null;
    }

    final type = tags.contains('poll')
        ? StoryType.poll
        : tags.contains('job')
            ? StoryType.job
            : StoryType.story;

    return Story(
      id: id,
      title: title,
      author: author,
      score: points ?? 0,
      commentCount: numComments ?? 0,
      postedAt: DateTime.fromMillisecondsSinceEpoch(created * 1000, isUtc: true),
      url: url,
      text: storyText,
      type: type,
    );
  }
}

extension AlgoliaSearchToStories on AlgoliaSearchDto {
  /// The showable stories on this page, in the order Algolia ranked them.
  List<Story> toStories() => [
        for (final hit in hits)
          if (hit.toStory() case final story?) story,
      ];
}
