import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  final base = ThemeData(
    colorSchemeSeed: const Color(0xFF2E6F57),
    useMaterial3: true,
  );

  return base.copyWith(
    scaffoldBackgroundColor: const Color(0xFFF7F5EF),
    appBarTheme: base.appBarTheme.copyWith(
      centerTitle: false,
      backgroundColor: const Color(0xFFF7F5EF),
    ),
    cardTheme: const CardTheme(
      color: Colors.white,
      margin: EdgeInsets.symmetric(vertical: 6),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      filled: true,
      fillColor: Colors.white,
    ),
  );
}
