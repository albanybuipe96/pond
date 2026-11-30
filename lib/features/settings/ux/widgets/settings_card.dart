import 'package:flutter/material.dart';
import 'package:pond/features/settings/ux/resources/dimens.dart'
    show SettingsDimens;
import 'package:pond/features/settings/ux/widgets/section_title.dart';

/// A titled card. A divider sits under the header and between each row.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(SettingsDimens.cardRadius);
    // The shadows live on the outer DecoratedBox; the fill is a Material so
    // ListTiles inside can paint their background and ink splashes on it.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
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
        child: Padding(
          padding: const EdgeInsets.all(SettingsDimens.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(title, icon: icon),
              for (final child in children) ...[
                const Divider(height: SettingsDimens.rowGap),
                child,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
