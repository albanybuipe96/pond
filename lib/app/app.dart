import 'package:flutter/material.dart';
import 'package:pond/app/app_dependencies.dart';
import 'package:pond/app/theme/app_theme.dart';
import 'package:pond/features/settings/ux/screens/settings_screen.dart';
import 'package:pond/features/settings/ux/screens/settings_view_model.dart';
import 'package:ripple/ripple.dart';

class PondApp extends StatelessWidget {
  const PondApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    final settings = dependencies.settings;
    return Observer<ThemeMode>(
      signal: settings.themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'Pond',
        themeMode: mode,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: ViewModelScope<SettingsViewModel>(
          create: () => SettingsViewModel(settings),
          builder: (context, viewModel) => SettingsScreen(viewModel: viewModel),
        ),
      ),
    );
  }
}
