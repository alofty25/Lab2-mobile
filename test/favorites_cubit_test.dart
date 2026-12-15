import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_test/state/favorites_cubit.dart';

// Lab 8, Task 3: unit tests for the FavoritesCubit.
// No load() here: _prefs stays null, so toggle() skips saving to the phone.
// Each test closes the Cubit (it holds a stream).
void main() {
  group('FavoritesCubit', () {
    test('starts with an empty set', () {
      final cubit = FavoritesCubit(); // Arrange

      expect(cubit.state, isEmpty); // Assert
      cubit.close();
    });

    test('toggle adds a name', () {
      final cubit = FavoritesCubit(); // Arrange

      cubit.toggle('Japan'); // Act

      expect(cubit.state, contains('Japan')); // Assert
      cubit.close();
    });

    test('toggling twice removes it', () {
      final cubit = FavoritesCubit();

      cubit.toggle('Japan');
      cubit.toggle('Japan');

      expect(cubit.state, isEmpty);
      cubit.close();
    });

    test('toggle emits a NEW set', () {
      final cubit = FavoritesCubit();
      final oldState = cubit.state;

      cubit.toggle('Italy');

      expect(identical(oldState, cubit.state), isFalse);
      cubit.close();
    });
  });
}
