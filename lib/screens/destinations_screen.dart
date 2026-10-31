// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/destination.dart';
import '../widgets/flag_image.dart';
import '../db_helper.dart';
import 'bucket_list_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  List<Destination> destinations = [];
  Set<String> favoriteNames = {};

  static const _favKey = 'favorite_destinations';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadCachedDestinations();
    fetchDestinations();
  }

  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedList = prefs.getStringList(_favKey) ?? [];
      if (mounted) {
        setState(() {
          favoriteNames = savedList.toSet();
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _loadCachedDestinations() async {
    try {
      final cached = await DBHelper.getCachedDestinations();
      if (mounted && destinations.isEmpty && cached.isNotEmpty) {
        setState(() {
          destinations = cached;
        });
      }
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
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favKey, favoriteNames.toList());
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
      if (mounted) {
        setState(() {
          destinations = fetched;
        });
      }
      await DBHelper.cacheDestinations(fetched);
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
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            tooltip: 'My Bucket List',
            onPressed: () {
              final favorited = destinations
                  .where((d) => favoriteNames.contains(d.name))
                  .toList();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BucketListScreen(
                    savedDestinations: favorited,
                  ),
                ),
              );
            },
          ),
        ],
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
