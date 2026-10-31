// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/destination.dart';
import 'db_helper.dart';

class DestinationsViewModel extends ChangeNotifier {
  List<Destination> destinations = [];
  Set<String> favoriteNames = {};
  bool isLoading = true;
  String? errorMessage;

  static const _favKey = 'favorite_destinations';

  List<Destination> get savedDestinations {
    return destinations
        .where((d) => favoriteNames.contains(d.name))
        .toList();
  }

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    await loadFavorites();
    await loadCachedDestinations();
    await fetchDestinations();

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedList = prefs.getStringList(_favKey) ?? [];
      favoriteNames = savedList.toSet();
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }

  Future<void> loadCachedDestinations() async {
    try {
      final cached = await DBHelper.getCachedDestinations();
      if (destinations.isEmpty && cached.isNotEmpty) {
        destinations = cached;
        notifyListeners();
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> fetchDestinations() async {
    try {
      final response = await Dio().get(
        'https://countries.dev/countries?fields=name,capital,region,population,alpha2Code',
      );
      final dataList = response.data as List;
      final fetched = dataList
          .map((e) => Destination.fromJson(e as Map<String, dynamic>))
          .toList();

      destinations = fetched;
      errorMessage = null;
      notifyListeners();

      await DBHelper.cacheDestinations(fetched);
    } catch (e) {
      print(e);
      if (destinations.isEmpty) {
        errorMessage = 'Failed to load destinations: $e';
      }
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String name) async {
    if (favoriteNames.contains(name)) {
      favoriteNames.remove(name);
    } else {
      favoriteNames.add(name);
    }
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favKey, favoriteNames.toList());
    } catch (e) {
      print(e);
    }
  }
}
