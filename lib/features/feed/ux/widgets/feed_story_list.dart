import 'package:flutter/material.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:pond/features/shared/ux/utils/open_story.dart';
import 'package:pond/features/shared/ux/widgets/story_tile.dart';
import 'package:ripple/ripple.dart';

/// The rows, as a sliver. Rebuilds when the stories or the compact-rows
/// setting change.
class FeedStoryList extends StatelessWidget {
  const FeedStoryList({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<FeedViewModel>();
    return ObserverAll(
      signals: [viewModel.visibleStories, viewModel.compactRows],
      builder: (context, _) {
        final stories = viewModel.visibleStories.value;
        final compact = viewModel.compactRows.value;
        return SliverList.builder(
          itemCount: stories.length,
          itemBuilder: (context, index) {
            final story = stories[index];
            return StoryTile(
              key: ValueKey(story.id),
              story: story,
              compact: compact,
              onTap: story.url == null ? null : () => openStory(context, story),
            );
          },
        );
      },
    );
  }
}
