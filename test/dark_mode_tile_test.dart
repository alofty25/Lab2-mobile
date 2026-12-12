import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lab2_test/state/theme_controller.dart';
import 'package:lab2_test/widgets/dark_mode_tile.dart';

// Lab 8, Task 4: widget tests for the Dark mode switch, on its own
// (no Firebase, no Profile screen).
void main() {
  /// Builds the tile on an invisible screen, with the ThemeController it
  /// needs above it. `.value` because the test made the controller itself and
  /// checks it afterwards.
  Future<void> pumpTile(WidgetTester tester, ThemeController controller) {
    return tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(home: Scaffold(body: DarkModeTile())),
      ),
    );
  }

  SwitchListTile switchTile(WidgetTester tester) =>
      tester.widget<SwitchListTile>(find.byType(SwitchListTile));

  testWidgets('Dark mode switch toggles the theme', (tester) async {
    // Arrange
    final controller = ThemeController();
    await pumpTile(tester, controller);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(switchTile(tester).value, isFalse);

    // Act
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump(); // rebuild once

    // Assert
    expect(controller.mode, ThemeMode.dark);
    expect(switchTile(tester).value, isTrue);
  });

  testWidgets('Tapping the switch twice goes back to light', (tester) async {
    // Arrange
    final controller = ThemeController();
    await pumpTile(tester, controller);

    // Act
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    // Assert
    expect(controller.mode, ThemeMode.light);
    expect(switchTile(tester).value, isFalse);
  });
}
