import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_test/state/theme_controller.dart';

// Lab 8, Task 3: unit tests for the ThemeController.
// Every test follows Arrange · Act · Assert.
void main() {
  group('ThemeController', () {
    test('starts in light mode', () {
      final controller = ThemeController(); // Arrange

      expect(controller.mode, ThemeMode.light); // Assert
    });

    test('one toggle gives dark mode', () {
      final controller = ThemeController(); // Arrange

      controller.toggle(); // Act

      expect(controller.mode, ThemeMode.dark); // Assert
    });

    test('two toggles give light mode again', () {
      final controller = ThemeController();

      controller.toggle();
      controller.toggle();

      expect(controller.mode, ThemeMode.light);
    });

    test('toggle notifies its listeners', () {
      final controller = ThemeController();
      var calls = 0;
      controller.addListener(() => calls++);

      controller.toggle();

      expect(calls, 1);
    });
  });
}
