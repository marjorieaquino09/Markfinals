import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    fontFamily: 'Arial',
    scaffoldBackgroundColor: Colors.transparent,
  );

  static BoxDecoration backgroundGradient = const BoxDecoration(
    gradient: LinearGradient(
      colors: [
        Color(0xFF1F2A44),
        Color(0xFF2E3E5C),
        Color(0xFF3F5A8A),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
}