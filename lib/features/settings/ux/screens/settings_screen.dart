import 'package:flutter/material.dart';
import 'package:pond/features/settings/ux/screens/settings_view.dart';
import 'package:pond/features/settings/ux/screens/settings_view_model.dart';
import 'package:pond/features/shared/platform/repositories/app_settings.dart';
import 'package:ripple/ripple.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
  });

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ViewModelScope(
      create: () => SettingsViewModel(settings),
      builder: (context, _) => const SettingsView(),
    );
  }
}
