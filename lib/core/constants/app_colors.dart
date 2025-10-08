// Core color constants and Material 3 color scheme for CarCode EG.
// Keep palette car-inspired: primary metallic blue, accent orange.

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand colors
  static const Color primary = Color(0xFF1976D2); // Blue
  static const Color secondary = Color(0xFFFF5722); // Orange
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color error = Color(0xFFD32F2F);

  // Neutral palette
  static const Color surfaceLight = Color(0xFFF7F9FC);
  static const Color surfaceDark = Color(0xFF121212);
  static const Color textPrimary = Color(0xFF0D0D0D);
  static const Color textSecondary = Color(0xFF6B7280);

  // Glassmorphism overlays
  static const Color glassLight = Color(0x66FFFFFF);
  static const Color glassDark = Color(0x661E1E1E);

  // Gradients
  static const List<Color> metallicGradient = [
    Color(0xFFB0BEC5),
    Color(0xFFCFD8DC),
    Color(0xFFEEEEEE),
  ];

  static const List<Color> blueMetallicGradient = [
    Color(0xFF0D47A1),
    Color(0xFF1976D2),
    Color(0xFF42A5F5),
  ];

  static ColorScheme lightColorScheme = const ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: Colors.white,
    secondary: secondary,
    onSecondary: Colors.white,
    error: error,
    onError: Colors.white,
    background: surfaceLight,
    onBackground: textPrimary,
    surface: Colors.white,
    onSurface: textPrimary,
  );

  static ColorScheme darkColorScheme = const ColorScheme(
    brightness: Brightness.dark,
    primary: primary,
    onPrimary: Colors.white,
    secondary: secondary,
    onSecondary: Colors.black,
    error: error,
    onError: Colors.white,
    background: surfaceDark,
    onBackground: Colors.white,
    surface: Color(0xFF1A1A1A),
    onSurface: Colors.white,
  );
}
