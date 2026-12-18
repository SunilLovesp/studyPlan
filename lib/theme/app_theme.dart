import 'package:flutter/material.dart';

const ink = Color(0xFF172522);
const muted = Color(0xFF77827E);
const green = Color(0xFF2B8066);
const canvas = Color(0xFFF6F7F3);

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: canvas,
    colorScheme: ColorScheme.fromSeed(seedColor: green, surface: canvas),
    fontFamily: 'Arial',
  );
}
