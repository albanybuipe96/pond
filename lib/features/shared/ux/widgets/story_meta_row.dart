import 'package:flutter/material.dart';
import 'package:pond/core/utils/time_ago.dart';
import 'package:pond/features/shared/platform/models/story.dart';
import 'package:pond/features/shared/ux/resources/story_dimens.dart';
import 'package:pond/features/shared/ux/resources/story_strings.dart';
import 'package:pond/features/shared/ux/widgets/meta_item.dart';

/// Score, comments, author and age. Jobs have no score or comments, and
/// compact mode drops the author and shortens the comment label.
class StoryMetaRow extends StatelessWidget {
  const StoryMetaRow({super.key, required this.story, required this.compact});

  final Story story;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isJob = story.type == StoryType.job;
    return Wrap(
      spacing: StoryDimens.metaSpacing,
      runSpacing: StoryDimens.metaIconGap,
      children: [
        if (!isJob) MetaItem(Icons.arrow_upward_rounded, '${story.score}'),
        if (!isJob)
          MetaItem(
            Icons.mode_comment_outlined,
            compact
                ? '${story.commentCount}'
                : StoryStrings.comments(story.commentCount),
          ),
        if (!compact) MetaItem(Icons.person_outline_rounded, story.author),
        MetaItem(Icons.schedule_rounded, timeAgo(story.postedAt)),
      ],
    );
  }
}
