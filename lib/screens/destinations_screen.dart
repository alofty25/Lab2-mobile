// ignore_for_file: avoid_print
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../calibration_store.dart';
import 'package:url_launcher/url_launcher.dart';
import '../destinations_view_model.dart';
import '../state/favorites_cubit.dart';
import '../widgets/flag_image.dart';
import '../widgets/animated_heart_button.dart';
import '../widgets/ninja_runner.dart';
import 'bucket_list_screen.dart';
import 'profile_screen.dart';
import 'buddies_screen.dart';
import 'cafes_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  final DestinationsViewModel viewModel = DestinationsViewModel();

  // ---- Lab 6, Task 3: Shake to Surprise Me ----
  StreamSubscription<AccelerometerEvent>? _shakeSub;
  List<double> _offsets = [0, 0, 0];
  static const double _shakeThreshold = 6.0; // m/s² away from gravity
  static const double _gravity = 9.81;
  DateTime _lastShake = DateTime.fromMillisecondsSinceEpoch(0);
  bool _dialogOpen = false;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    viewModel.load();
    _loadOffsets();
    _shakeSub = accelerometerEventStream().listen(
      _onAccelerometer,
      onError: (Object e) {
        // Device has no accelerometer (or it failed) — shake is simply disabled.
        print('Accelerometer unavailable: $e');
      },
      cancelOnError: true,
    );
  }

  Future<void> _loadOffsets() async {
    final o = await CalibrationStore.load();
    if (mounted) setState(() => _offsets = o);
  }

  void _onAccelerometer(AccelerometerEvent e) {
    final x = e.x - _offsets[0];
    final y = e.y - _offsets[1];
    final z = e.z - _offsets[2];
    final force = sqrt(x * x + y * y + z * z);
    if ((force - _gravity).abs() <= _shakeThreshold) return;

    final now = DateTime.now();
    if (now.difference(_lastShake) < const Duration(seconds: 1)) return;
    if (_dialogOpen) return;
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    if (viewModel.destinations.isEmpty) return;

    _lastShake = now;
    _showSurprise();
  }

  Future<void> _showSurprise() async {
    _dialogOpen = true;
    // Lab 8, Task 2: grab the Cubit while surely in the screen's context,
    // then use that same object in the dialog button.
    final favorites = context.read<FavoritesCubit>();
    final list = viewModel.destinations;
    var d = list[_random.nextInt(list.length)];
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Surprise destination!'),
              content: Row(
                children: [
                  FlagImage(url: d.flagUrl, countryName: d.name),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(d.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => setDialogState(() => d = list[_random.nextInt(list.length)]),
                  child: const Text('Shake again'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (!favorites.state.contains(d.name)) {
                      favorites.toggle(d.name);
                    }
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Save to Bucket List'),
                ),
              ],
            );
          },
        );
      },
    );
    _dialogOpen = false;
    _lastShake = DateTime.now(); // don't re-trigger from the same shake
  }

  @override
  void dispose() {
    _shakeSub?.cancel();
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

  // Lab 8, Task 2: read the saved names once from the Cubit and pass the
  // matching destinations to the Bucket List.
  void _openBucketList() {
    final saved = context.read<FavoritesCubit>().state;
    final list = viewModel.destinations
        .where((d) => saved.contains(d.name))
        .toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BucketListScreen(savedDestinations: list),
      ),
    );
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
                onPressed: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                  // The user may have recalibrated in the Sensor Lab.
                  await _loadOffsets();
                },
              ),
              IconButton(
                icon: const Icon(Icons.local_cafe),
                tooltip: 'Cafes Near You',
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CafesScreen()));
                },
              ),
              IconButton(
                icon: const Icon(Icons.bookmark),
                tooltip: 'My Bucket List',
                onPressed: _openBucketList,
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(child: _buildBody()),
                const Divider(height: 1),
                const SizedBox(height: 72, child: NinjaRunner()),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    if (viewModel.destinations.isNotEmpty) {
      // Lab 8, Task 2: the list redraws whenever the Cubit emits a new set.
      return BlocBuilder<FavoritesCubit, Set<String>>(
        builder: (context, favoriteNames) => ListView.builder(
          itemCount: viewModel.destinations.length,
          padding: const EdgeInsets.all(12),
          itemBuilder: (context, index) {
            final d = viewModel.destinations[index];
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
                    AnimatedHeartButton(
                      key: ValueKey(d.name),
                      isFavorite: isFavorite,
                      onPressed: () =>
                          context.read<FavoritesCubit>().toggle(d.name),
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
