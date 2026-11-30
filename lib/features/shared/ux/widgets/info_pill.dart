import 'package:flutter/material.dart';
import 'package:pond/features/shared/ux/resources/dimens.dart';

/// A small tonal capsule with an icon and a label.
class InfoPill extends StatelessWidget {
  const InfoPill({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = scheme.onSecondaryContainer;
    return Material(
      color: scheme.secondaryContainer.withValues(alpha: 0.7),
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HeaderDimens.pillHorizontal,
          vertical: HeaderDimens.pillVertical,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: HeaderDimens.pillIconSize, color: color),
            const SizedBox(width: HeaderDimens.pillIconGap),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: color,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
