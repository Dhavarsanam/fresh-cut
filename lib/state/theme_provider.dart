import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'service_providers.dart';

/// Light is the app's primary look; dark is an opt-in alternative. The app
/// never follows the OS setting, so every user starts in light mode.
class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._ref) : super(_parse(_ref.read(prefsServiceProvider).themeMode));

  final Ref _ref;

  // Anything other than an explicit 'dark' (including an older saved
  // 'system' value) resolves to light.
  static ThemeMode _parse(String value) => value == 'dark' ? ThemeMode.dark : ThemeMode.light;

  bool get isDark => state == ThemeMode.dark;

  void setDark(bool dark) {
    final mode = dark ? ThemeMode.dark : ThemeMode.light;
    state = mode;
    _ref.read(prefsServiceProvider).setThemeMode(mode.name);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  return ThemeModeController(ref);
});
