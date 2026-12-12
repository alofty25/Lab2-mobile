import 'package:flutter/material.dart';

/// Lab 8, Task 1: the app's theme, shared through Provider.
///
/// Screens read [mode] with `context.watch<ThemeController>()` and change it
/// with `context.read<ThemeController>().toggle()`. Nobody passes it down.
class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;

  void toggle() {
    _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners(); // "I changed": every watch() rebuilds
  }
}
