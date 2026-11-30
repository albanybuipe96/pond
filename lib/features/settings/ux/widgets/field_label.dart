import 'package:flutter/material.dart';
import 'package:pond/features/settings/ux/resources/dimens.dart'
    show SettingsDimens;

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: SettingsDimens.labelGap),
        child: Text(text, style: Theme.of(context).textTheme.labelLarge),
      );
}
