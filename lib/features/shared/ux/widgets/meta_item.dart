import 'package:flutter/material.dart';
import 'package:pond/features/shared/ux/resources/story_dimens.dart';

/// A small icon followed by a label, used in a story's meta row.
class MetaItem extends StatelessWidget {
  const MetaItem(this.icon, this.label, {super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: StoryDimens.metaIconSize,
          color: scheme.onSurfaceVariant,
        ),
        const SizedBox(width: StoryDimens.metaIconGap),
        Text(label, style: style),
      ],
    );
  }
}
