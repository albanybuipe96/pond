import 'package:flutter/material.dart';

abstract final class AppTheme {
  /// Hacker News orange.
  static const _seed = Color(0xFFFF6600);

  static ThemeData light() => ThemeData(colorSchemeSeed: _seed);

  static ThemeData dark() =>
      ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark);
}
