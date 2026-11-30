import 'package:flutter/material.dart';
import 'package:pond/features/settings/ux/resources/dimens.dart'
    show SettingsDimens;

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = this.icon;
    return Padding(
      padding: const EdgeInsets.only(bottom: SettingsDimens.labelGap),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: SettingsDimens.labelIconGap),
          ],
          Text(text, style: theme.textTheme.labelLarge),
        ],
      ),
    );
  }
}
