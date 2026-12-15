import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/start_screen.dart';
import 'services/presence_service.dart';
import 'state/favorites_cubit.dart';
import 'state/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      name: kIsWeb ? null : 'GameVerseApp',
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  if (FirebaseAuth.instance.currentUser != null) {
    PresenceService.start();
  }
  // Lab 8, Tasks 1 + 2: shared state lives above every route.
  // Changed this? Hot restart (hot reload does not run main() again).
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        // ..load() calls load() but still hands the Cubit to BlocProvider.
        BlocProvider(create: (_) => FavoritesCubit()..load()),
      ],
      child: const GameVerseApp(),
    ),
  );
}

class GameVerseApp extends StatefulWidget {
  const GameVerseApp({super.key});

  @override
  State<GameVerseApp> createState() => _GameVerseAppState();
}

class _GameVerseAppState extends State<GameVerseApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      PresenceService.setOnline();
    } else if (state == AppLifecycleState.paused) {
      PresenceService.setOffline();
    }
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
      // watch(): this MaterialApp rebuilds whenever the theme toggles.
      themeMode: context.watch<ThemeController>().mode,
      home: const StartScreen(),
    );
  }
}
