import 'package:flutter/material.dart';
import 'package:pond/features/search/ux/screens/search_view_model.dart';
import 'package:pond/features/search/ux/widgets/search_empty_view.dart';
import 'package:pond/features/search/ux/widgets/search_footer.dart';
import 'package:pond/features/shared/ux/utils/open_story.dart';
import 'package:pond/features/shared/ux/widgets/story_tile.dart';
import 'package:ripple/ripple.dart';

/// The rows and footer, as slivers, or the empty view when nothing matched.
/// Rebuilds when the stories or the compact-rows setting change.
class SearchResults extends StatelessWidget {
  const SearchResults({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<SearchViewModel>();
    return ObserverAll(
      signals: [viewModel.stories, viewModel.compactRows],
      builder: (context, _) {
        final stories = viewModel.stories.value;
        if (stories.isEmpty) return const SearchEmptyView();
        final compact = viewModel.compactRows.value;
        return SliverMainAxisGroup(
          slivers: [
            SliverList.builder(
              itemCount: stories.length,
              itemBuilder: (context, index) {
                final story = stories[index];
                return StoryTile(
                  key: ValueKey(story.id),
                  story: story,
                  compact: compact,
                  onTap:
                      story.url == null ? null : () => openStory(context, story),
                );
              },
            ),
            const SliverToBoxAdapter(child: SearchFooter()),
          ],
        );
      },
    );
  }
}
