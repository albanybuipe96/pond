import 'package:pond/features/saved/platform/models/saved_story.dart';
import 'package:pond/features/saved/platform/models/saved_story_row.dart';
import 'package:pond/features/shared/platform/models/story.dart';

extension SavedRowToSaved on SavedStoryRow {
  SavedStory toSaved() => SavedStory(
        story: Story(
          id: storyId,
          title: title,
          author: author,
          score: score,
          commentCount: commentCount,
          postedAt: DateTime.fromMillisecondsSinceEpoch(postedAtMs, isUtc: true),
          url: url,
          text: body,
          // An unknown name (from a newer app version) falls back to a story.
          type: StoryType.values.asNameMap()[type] ?? StoryType.story,
        ),
        savedAt: DateTime.fromMillisecondsSinceEpoch(savedAtMs, isUtc: true),
        note: note,
        tags: tags,
      );
}

extension SavedToRow on SavedStory {
  SavedStoryRow toRow() => SavedStoryRow(
        storyId: story.id,
        title: story.title,
        url: story.url,
        body: story.text,
        author: story.author,
        score: story.score,
        commentCount: story.commentCount,
        postedAtMs: story.postedAt.millisecondsSinceEpoch,
        type: story.type.name,
        savedAtMs: savedAt.millisecondsSinceEpoch,
        note: note,
        tags: tags,
      );
}
