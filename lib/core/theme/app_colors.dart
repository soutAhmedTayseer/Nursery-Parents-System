import 'package:flutter/material.dart';

class AppColors {
  // Background color from your Figma XML
  static const Color splashBackground = Color(0xFFFCF9F4);
  
  static const Color textPrimary = Color(0xFF1E1E1E);
  static const Color textSecondary = Color(0xFF757575);

  static const Color background = Color(0xFFFCF9F4);
  static const Color primaryGreen = Color(0xFF6B9B64);
  static const Color inputBackground = Color(0xFFEBE9E0);
  static const Color brownLink = Color(0xFF8B5A42);

  static const Color darkGreen = Color(0xFF2E6135);
  static const Color lightOrange = Color(0xFFF6D8C2);

  /// Card backgrounds for the special-offer carousel, cycled by position.
  ///
  /// The contract deliberately stores no colour on a `Plan` (contract §2) —
  /// those are design tokens, so they live here. Cycling by position means an
  /// offer the nursery adds later still gets a colour instead of rendering
  /// blank.
  static const List<Color> offerPalette = [
    Color(0xFFFFE0B2), // peach
    Color(0xFFFFECCC), // light orange
  ];
}
