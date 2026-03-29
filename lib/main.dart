import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/editor_screen.dart';

void main() {
  runApp(const ProviderScope(child: PhotoCabinApp()));
}

class PhotoCabinApp extends StatelessWidget {
  const PhotoCabinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PhotoCabin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8C52FF),     // Deep purple similar to pro tools
          secondary: Color(0xFFFF52A2),   // Neon pink accents
          surface: Color(0xFF2D2D3A),     // Panels
        ),
        scaffoldBackgroundColor: const Color(0xFF1E1E2C), // Sleek deep space background
        useMaterial3: true,
        fontFamily: 'Segoe UI',
      ),
      home: const EditorScreen(),
    );
  }
}
