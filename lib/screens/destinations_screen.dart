// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/destination.dart';
import '../widgets/flag_image.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  List<Destination> destinations = [];
  Set<String> favoriteNames = {};

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const _favKey = 'favorite_destinations';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    fetchDestinations();
  }

  Future<void> _loadFavorites() async {
    try {
      final savedList = await _prefs.getStringList(_favKey) ?? [];
      setState(() {
        favoriteNames = savedList.toSet();
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> _toggleFavorite(String name) async {
    setState(() {
      if (favoriteNames.contains(name)) {
        favoriteNames.remove(name);
      } else {
        favoriteNames.add(name);
      }
    });
    try {
      await _prefs.setStringList(_favKey, favoriteNames.toList());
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
      setState(() {
        destinations = fetched;
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> _openWikiUrl(String countryName) async {
    final uri = Uri.parse(
      'https://en.wikipedia.org/wiki/${Uri.encodeComponent(countryName)}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Destinations'),
      ),
      body: SafeArea(
        child: destinations.isEmpty
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : ListView.builder(
                itemCount: destinations.length,
                padding: const EdgeInsets.all(12),
                itemBuilder: (context, index) {
                  final d = destinations[index];
                  final isFavorite = favoriteNames.contains(d.name);

                  return Card(
                    child: ListTile(
                      leading: FlagImage(
                        url: d.flagUrl,
                        countryName: d.name,
                      ),
                      title: Text(d.name),
                      subtitle: Text(
                        'Capital: ${d.capital} | Region: ${d.region} | Pop: ${d.population}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isFavorite ? Colors.red : Colors.grey,
                            ),
                            onPressed: () => _toggleFavorite(d.name),
                          ),
                          IconButton(
                            icon: const Icon(Icons.open_in_new, size: 20),
                            onPressed: () => _openWikiUrl(d.name),
                          ),
                        ],
                      ),
                      onTap: () => _openWikiUrl(d.name),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
