import 'package:flutter/material.dart';
import 'package:pond/features/feed/ux/resources/dimens.dart';
import 'package:pond/features/feed/ux/resources/strings.dart';
import 'package:pond/features/feed/ux/widgets/story_meta_row.dart';
import 'package:pond/features/shared/platform/models/story.dart';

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
    final radius = BorderRadius.circular(FeedDimens.tileRadius);
    final padding =
        compact ? FeedDimens.tilePaddingCompact : FeedDimens.tilePadding;

    // Material owns fill, border and clipping so the ink splash is visible.
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: FeedDimens.pagePadding,
        vertical:
            (compact ? FeedDimens.tileGapCompact : FeedDimens.tileGap) / 2,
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
                  const SizedBox(height: FeedDimens.titleGap),
                  Text(
                    _source(story),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
                const SizedBox(height: FeedDimens.titleGap),
                StoryMetaRow(story: story, compact: compact),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _source(Story story) {
    if (story.type == StoryType.job) return FeedStrings.jobLabel;
    final host = story.url == null ? null : Uri.tryParse(story.url!)?.host;
    if (host == null || host.isEmpty) return FeedStrings.textPostLabel;
    return host.startsWith('www.') ? host.substring(4) : host;
  }
}
