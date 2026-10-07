import 'package:flutter/material.dart';
import 'screens/start_screen.dart';

void main() {
  runApp(const GameVerseApp());
}

class GameVerseApp extends StatefulWidget {
  const GameVerseApp({super.key});

  @override
  State<GameVerseApp> createState() => _GameVerseAppState();
}

class _GameVerseAppState extends State<GameVerseApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    const seedColor = Colors.deepPurple;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _themeMode,
      home: StartScreen(onToggleTheme: _toggleTheme),
    );
  }
}
