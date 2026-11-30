import 'package:flutter/material.dart';
import 'package:pond/features/settings/ux/resources/dimens.dart'
    show SettingsDimens;

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(SettingsDimens.iconBoxRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(SettingsDimens.iconBoxPadding),
            child: Icon(icon, size: 22, color: scheme.onPrimaryContainer),
          ),
        ),
        const SizedBox(width: SettingsDimens.titleGap),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
