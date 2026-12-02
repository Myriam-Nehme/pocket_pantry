import 'package:flutter/material.dart';

import 'list_screen.dart';

void main() {
  runApp(const PocketPantryApp());
}

class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF2E7D32), // green, like fresh food
        scaffoldBackgroundColor: const Color(0xFFF4F7F2),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: const ListScreen(),
    );
  }
}
