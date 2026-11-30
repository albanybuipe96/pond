import 'package:flutter/material.dart';
import 'package:pond/features/shared/platform/models/story.dart';
import 'package:pond/features/shared/ux/resources/story_dimens.dart';
import 'package:pond/features/shared/ux/resources/story_strings.dart';
import 'package:pond/features/shared/ux/widgets/story_meta_row.dart';

class StoryTile extends StatelessWidget {
  const StoryTile({
    super.key,
    required this.story,
    required this.compact,
    this.onTap,
  });

  final Story story;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(StoryDimens.tileRadius);
    final padding =
        compact ? StoryDimens.tilePaddingCompact : StoryDimens.tilePadding;

    // Material owns fill, border and clipping so the ink splash is visible.
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: StoryDimens.horizontalMargin,
        vertical:
            (compact ? StoryDimens.tileGapCompact : StoryDimens.tileGap) / 2,
      ),
      child: Material(
        color: scheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story.title,
                  maxLines: compact ? 1 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                if (!compact) ...[
                  const SizedBox(height: StoryDimens.titleGap),
                  Text(
                    _source(story),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
                const SizedBox(height: StoryDimens.titleGap),
                StoryMetaRow(story: story, compact: compact),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _source(Story story) {
    if (story.type == StoryType.job) return StoryStrings.jobLabel;
    final host = story.url == null ? null : Uri.tryParse(story.url!)?.host;
    if (host == null || host.isEmpty) return StoryStrings.textPostLabel;
    return host.startsWith('www.') ? host.substring(4) : host;
  }
}
