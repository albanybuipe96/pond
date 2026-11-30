import 'package:flutter/material.dart';
import 'package:pond/app/app_dependencies.dart';

/// Placeholder root. Replaced by the real app (theme from AppSettings,
/// route table, bottom-bar shell) once the features exist.
class PondApp extends StatelessWidget {
  const PondApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Pond is ready'))),
    );
  }
}