import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/destination.dart';
import '../widgets/flag_image.dart';

class BucketListScreen extends StatelessWidget {
  final List<Destination> savedDestinations;

  const BucketListScreen({
    super.key,
    required this.savedDestinations,
  });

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
        title: const Text('My Bucket List'),
      ),
      body: SafeArea(
        child: savedDestinations.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bookmark_border,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Your bucket list is empty!',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Favorite some destinations to see them here.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                itemCount: savedDestinations.length,
                padding: const EdgeInsets.all(12),
                itemBuilder: (context, index) {
                  final d = savedDestinations[index];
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
                      trailing: const Icon(Icons.open_in_new, size: 20),
                      onTap: () => _openWikiUrl(d.name),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
