// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/destination.dart';
import '../widgets/flag_image.dart';
import 'flag_web_view_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  List<Destination> destinations = [];

  @override
  void initState() {
    super.initState();
    fetchDestinations();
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
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FlagWebViewScreen(
                              title: d.name,
                              url: 'https://en.wikipedia.org/wiki/${Uri.encodeComponent(d.name)}',
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
