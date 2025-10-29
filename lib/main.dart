import 'package:cipher/views/auth/auth_check_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Import Hive
import 'package:cipher/services/hive_service.dart'; // <-- FIX: Add this import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // --- NEW HIVE SETUP ---
  await Hive.initFlutter();
  
  // FIX: We must register our models before running the app
  HiveService.registerAdapters();
  // --- END NEW SETUP ---

  runApp(
    const ProviderScope(
      child: CipherApp(),
    ),
  );
}

class CipherApp extends StatelessWidget {
  const CipherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cipher',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.blueAccent,
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1B1B1B),
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueAccent,
          secondary: Colors.tealAccent,
          surface: Color(0xFF1B1B1B),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1B1B1B),
          elevation: 0,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12.0)),
          ),
        ),
      ),
      home: const AuthCheckScreen(),
    );
  }
}