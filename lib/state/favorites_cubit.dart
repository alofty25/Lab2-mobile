import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lab 8, Task 2: the saved (favorite) destinations.
///
/// The state is the set of saved destination names. Screens draw it with
/// `BlocBuilder<FavoritesCubit, Set<String>>` and change it with
/// `context.read<FavoritesCubit>().toggle(name)`.
///
/// The SharedPreferencesWithCache code moved in here from
/// DestinationsViewModel (it used to live in the screen's view model).
class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit() : super(<String>{}); // starts empty

  static const _favKey = 'favorite_destinations';
  SharedPreferencesWithCache? _prefs;

  /// Creates the prefs, reads the saved names and emits them.
  Future<void> load() async {
    try {
      _prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {_favKey},
        ),
      );
      if (isClosed) return;
      emit((_prefs!.getStringList(_favKey) ?? []).toSet());
    } catch (e) {
      debugPrint('Could not load favorites: $e');
    }
  }

  /// Adds [name] if it is not saved, removes it if it is.
  ///
  /// Always emits a NEW set: emit() ignores the same Set object even if it
  /// was changed, and then nothing would rebuild.
  /// `_prefs?.` means this also works before load() (as in the unit tests):
  /// it simply skips saving.
  void toggle(String name) {
    final next = Set<String>.from(state); // a NEW set
    if (next.contains(name)) {
      next.remove(name);
    } else {
      next.add(name);
    }
    emit(next);
    _prefs?.setStringList(_favKey, next.toList());
  }
}
