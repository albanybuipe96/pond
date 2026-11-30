import 'package:flutter/material.dart';
import 'package:pond/features/settings/ux/resources/dimens.dart'
    show SettingsDimens;
import 'package:ripple/ripple.dart';

/// One chip per enum value; rebuilds only when [selected] changes.
class EnumChoiceChips<T extends Enum> extends StatelessWidget {
  const EnumChoiceChips({
    super.key,
    required this.values,
    required this.selected,
    required this.labelFor,
    required this.onSelected,
    this.iconFor,
  });

  final List<T> values;
  final ReadSignal<T> selected;
  final String Function(T value) labelFor;
  final ValueChanged<T> onSelected;

  /// When given, each chip shows this icon instead of a check mark.
  final IconData Function(T value)? iconFor;

  @override
  Widget build(BuildContext context) {
    final iconFor = this.iconFor;
    return Observer<T>(
      signal: selected,
      builder: (context, current, _) => Wrap(
        spacing: SettingsDimens.chipSpacing,
        runSpacing: SettingsDimens.chipSpacing,
        children: [
          for (final value in values)
            ChoiceChip(
              avatar: iconFor == null ? null : Icon(iconFor(value), size: 18),
              showCheckmark: iconFor == null,
              label: Text(labelFor(value)),
              selected: value == current,
              onSelected: (_) => onSelected(value),
            ),
        ],
      ),
    );
  }
}
