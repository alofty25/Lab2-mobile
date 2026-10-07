import 'package:flutter/material.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  final List<Map<String, String>> games = const [
    {'name': 'The Legend of Zelda', 'category': 'Adventure'},
    {'name': 'Elden Ring', 'category': 'Action RPG'},
    {'name': 'Super Mario Odyssey', 'category': 'Platformer'},
    {'name': 'Minecraft', 'category': 'Sandbox'},
    {'name': 'Cyberpunk 2077', 'category': 'Cyberpunk RPG'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Games'),
      ),
      body: SafeArea(
        child: ListView.builder(
          itemCount: games.length,
          padding: const EdgeInsets.all(12),
          itemBuilder: (context, index) {
            final game = games[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.gamepad),
                title: Text(game['name'] ?? ''),
                subtitle: Text(game['category'] ?? ''),
              ),
            );
          },
        ),
      ),
    );
  }
}
