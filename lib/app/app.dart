import 'package:flutter/material.dart';
import 'package:pond/app/app_dependencies.dart';
import 'package:pond/app/screens/app_shell.dart';
import 'package:pond/app/theme/app_theme.dart';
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
        home: AppShell(dependencies: dependencies),
      ),
    );
  }
}
