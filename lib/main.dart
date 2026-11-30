import 'package:flutter/widgets.dart';
import 'package:pond/app/app.dart';
import 'package:pond/app/app_dependencies.dart';
import 'package:pond/app/boot_gate.dart';
import 'package:pond/app/bootstrap.dart';
import 'package:pond/core/result/result.dart';
import 'package:ripple/ripple.dart';

/// ripple's AsyncSignal wants a load that throws on failure; bootstrap
/// returns a Result, so a Failure is thrown here and nowhere else.
Future<AppDependencies> _boot() async => switch (await bootstrap()) {
  Success<AppDependencies>(:final data) => data,
  Failure<AppDependencies>(:final failure) => throw failure,
};

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lives as long as the app, so it is never disposed.
  final boot = AsyncSignal<AppDependencies>(_boot, label: 'boot');

  runApp(
    BootGate(
      boot: boot,
      builder: (dependencies) => PondApp(dependencies: dependencies),
    ),
  );
}