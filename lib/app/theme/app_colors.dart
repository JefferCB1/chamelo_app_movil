import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary brand colors
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF111111);
  static const Color surfaceVariant = Color(0xFF1A1A1A);
  static const Color cardBackground = Color(0xFF161616);

  // Text colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textTertiary = Color(0xFF6E6E6E);

  // Accent colors
  static const Color accent = Color(0xFF007AFF);
  static const Color accentLight = Color(0xFF4DA3FF);

  // UI elements
  static const Color divider = Color(0xFF2A2A2A);
  static const Color border = Color(0xFF333333);
  static const Color inputBorder = Color(0xFFFFFFFF);
  static const Color iconDefault = Color(0xFFFFFFFF);

  // Status colors
  static const Color success = Color(0xFF34C759);
  static const Color error = Color(0xFFFF3B30);
  static const Color warning = Color(0xFFFF9500);

  // Button colors
  static const Color buttonPrimary = Color(0xFFFFFFFF);
  static const Color buttonPrimaryText = Color(0xFF000000);
  static const Color buttonSecondary = Colors.transparent;
  static const Color buttonSecondaryText = Color(0xFFFFFFFF);

  // Gradient
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Colors.transparent,
      Color(0xCC000000),
    ],
  );

  static const LinearGradient shimmerGradient = LinearGradient(
    colors: [
      Color(0xFF1A1A1A),
      Color(0xFF2A2A2A),
      Color(0xFF1A1A1A),
    ],
  );
}
