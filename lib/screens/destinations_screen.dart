// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../destinations_view_model.dart';
import '../widgets/flag_image.dart';
import 'bucket_list_screen.dart';
import 'profile_screen.dart';
import 'buddies_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  final DestinationsViewModel viewModel = DestinationsViewModel();

  @override
  void initState() {
    super.initState();
    viewModel.load();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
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
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Explore Destinations'),
            actions: [
              IconButton(
                icon: const Icon(Icons.groups),
                tooltip: 'Buddies',
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const BuddiesScreen()));
                },
              ),
              IconButton(
                icon: const Icon(Icons.person),
                tooltip: 'My Profile',
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                },
              ),
              IconButton(
                icon: const Icon(Icons.bookmark),
                tooltip: 'My Bucket List',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BucketListScreen(
                        savedDestinations: viewModel.savedDestinations,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: SafeArea(
            child: _buildBody(),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    if (viewModel.destinations.isNotEmpty) {
      return ListView.builder(
        itemCount: viewModel.destinations.length,
        padding: const EdgeInsets.all(12),
        itemBuilder: (context, index) {
          final d = viewModel.destinations[index];
          final isFavorite = viewModel.favoriteNames.contains(d.name);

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
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.grey,
                    ),
                    onPressed: () => viewModel.toggleFavorite(d.name),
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
      );
    }

    if (viewModel.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            viewModel.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    return const Center(
      child: Text('No destinations found.'),
    );
  }
}
