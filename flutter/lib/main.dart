import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';

/// Chai Stall Puzzle — Flutter + Flame.
///
/// Entry point. Portrait only (the game is designed portrait),
/// immersive where safe, and the home screen is the first route.
/// The Flame game is created per GameScreen, not here — so the
/// game loop only runs while playing (battery + memory win).
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const ChaiStallApp());
}

class ChaiStallApp extends StatelessWidget {
  const ChaiStallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chai Stall Puzzle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
