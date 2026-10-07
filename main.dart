import 'package:flutter/material.dart';

void main() {
  runApp(const WanderlyApp());
}


class WanderlyApp extends StatelessWidget {
  const WanderlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xAADBB0B0),
        body: Center(
          // Badge, name, tagline
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Color(0xFFD9A441),
                child: Icon(Icons.explore, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 16),
              const Text(
                'Wanderly',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explore the world, one city at a time',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 32),
               // button
              ElevatedButton(
                onPressed: () {},
                child: const Text('Start Exploring'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}