import 'package:flutter/material.dart';
import 'package:pond/app/app_dependencies.dart';
import 'package:pond/app/screens/boot_failure_screen.dart';
import 'package:pond/core/errors/app_failure.dart';
import 'package:ripple/ripple.dart';

/// Shows a spinner while [boot] loads, an error screen with retry if it
/// fails, and the app once its dependencies are ready.
class BootGate extends StatelessWidget {
  const BootGate({super.key, required this.boot, required this.builder});

  final AsyncSignal<AppDependencies> boot;
  final Widget Function(AppDependencies dependencies) builder;

  @override
  Widget build(BuildContext context) {
    return Observer.async<AppDependencies>(
      signal: boot,
      data: (_, dependencies) => builder(dependencies),
      loading: (_) => const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      error: (_, error, __) => MaterialApp(
        home: BootFailureScreen(
          message: error is AppFailure ? error.message : '$error',
          onRetry: boot.reload,
        ),
      ),
    );
  }
}
