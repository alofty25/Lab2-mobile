// ignore_for_file: avoid_print
// Lab 8, Task 2: favorites moved out to lib/state/favorites_cubit.dart.
// This view model now only loads the destinations list.

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'models/destination.dart';
import 'db_helper.dart';

class DestinationsViewModel extends ChangeNotifier {
  List<Destination> destinations = [];
  bool isLoading = true;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    await loadCachedDestinations();
    await fetchDestinations();

    isLoading = false;
    notifyListeners();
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
}
