import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

/// Lab 6, Task 4: a location-aware list of nearby cafes.
class Cafe {
  final String name;
  final double lat;
  final double lng;
  const Cafe(this.name, this.lat, this.lng);
}

// Placeholder coordinates — replace with real places near you.
const List<Cafe> cafes = [
  Cafe('Cilantro – Tahrir', 30.0444, 31.2357),
  Cafe('Beano\'s – Zamalek', 30.0626, 31.2197),
  Cafe('El Fishawy – Khan el-Khalili', 30.0477, 31.2623),
  Cafe('Costa – Heliopolis', 30.0911, 31.3225),
  Cafe('Starbucks – Maadi', 29.9602, 31.2569),
];

class CafesScreen extends StatefulWidget {
  const CafesScreen({super.key});

  @override
  State<CafesScreen> createState() => _CafesScreenState();
}

class _CafesScreenState extends State<CafesScreen> {
  static const double _checkInRadiusMetres = 100;

  Position? _position;
  String? _error;
  bool _approximate = false;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  /// The lecture's _determinePosition(), unchanged except for the timeLimit.
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(timeLimit: Duration(seconds: 15)),
    );
  }

  Future<void> _locate() async {
    setState(() {
      _position = null;
      _error = null;
    });
    try {
      final pos = await _determinePosition();
      bool approximate = false;
      try {
        approximate = await Geolocator.getLocationAccuracy() ==
            LocationAccuracyStatus.reduced;
      } catch (_) {
        // Not supported on every platform (e.g. web) — assume precise.
      }
      if (!mounted) return;
      setState(() {
        _position = pos;
        _approximate = approximate;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _error =
          'Could not get a location fix within 15 seconds. Try moving near a window or outdoors.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  bool get _serviceOff => _error?.contains('services are disabled') ?? false;
  bool get _deniedForever => _error?.contains('permanently denied') ?? false;

  Future<void> _openSettings() async {
    if (_serviceOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cafes Near You')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_position == null && _error == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_off, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _locate, child: const Text('Try again')),
              if (_serviceOff || _deniedForever)
                TextButton(onPressed: _openSettings, child: const Text('Open settings')),
            ],
          ),
        ),
      );
    }

    final pos = _position!;
    final sorted = cafes
        .map((c) => (
              cafe: c,
              metres: Geolocator.distanceBetween(pos.latitude, pos.longitude, c.lat, c.lng),
            ))
        .toList()
      ..sort((a, b) => a.metres.compareTo(b.metres));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              const Icon(Icons.my_location, size: 18),
              const SizedBox(width: 8),
              Text('Accurate to ± ${pos.accuracy.toStringAsFixed(0)} m'),
            ],
          ),
        ),
        if (_approximate)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.orange),
                SizedBox(width: 8),
                Expanded(
                  child: Text('You chose Approximate location: Check In needs Precise.'),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _locate,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: sorted.length,
              itemBuilder: (context, i) {
                final entry = sorted[i];
                final canCheckIn = !_approximate && entry.metres <= _checkInRadiusMetres;
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.local_cafe),
                    title: Text(entry.cafe.name),
                    subtitle: Text('${(entry.metres / 1000).toStringAsFixed(2)} km away'),
                    trailing: ElevatedButton(
                      onPressed: canCheckIn
                          ? () => ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Checked in at ${entry.cafe.name} ☕')),
                              )
                          : null,
                      child: const Text('Check In'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
