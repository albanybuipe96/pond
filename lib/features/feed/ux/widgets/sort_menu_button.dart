import 'package:flutter/material.dart';
import 'package:pond/features/feed/ux/resources/strings.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';
import 'package:pond/features/shared/ux/resources/icons.dart';
import 'package:pond/features/shared/ux/resources/labels.dart';
import 'package:ripple/ripple.dart';

/// Changes the sort without opening Settings.
class SortMenuButton extends StatelessWidget {
  const SortMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<FeedViewModel>();
    return Observer<StorySort>(
      signal: viewModel.sort,
      builder: (context, sort, _) => PopupMenuButton<StorySort>(
        tooltip: FeedStrings.sortTooltip,
        icon: const Icon(Icons.sort_rounded),
        initialValue: sort,
        onSelected: viewModel.setSort,
        itemBuilder: (context) => [
          for (final value in StorySort.values)
            PopupMenuItem<StorySort>(
              value: value,
              child: Row(
                children: [
                  Icon(SharedIcons.storySort(value), size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(SharedLabels.storySort(value))),
                  if (value == sort) const Icon(Icons.check_rounded, size: 20),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
