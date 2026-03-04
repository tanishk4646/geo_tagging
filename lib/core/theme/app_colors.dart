

import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors (from your settings screen)
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color secondaryGreen = Color(0xFF4CAF50);
  static const Color lightGreen = Color(0xFF81C784);
  static const Color darkGreen = Color(0xFF1B5E20);
  static const Color accentGreen = Color(0xFF66BB6A);
  static const Color surfaceGreen = Color(0xFFE8F5E9);
  static const Color backgroundGreen = Color(0xFFC8E6C9);
  static const Color grey400 = Color(0xFF9CA3AF);

  // Accent Colors
  static const Color warningYellow = Color(0xFFFBC02D);
  static const Color errorRed = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFF57C00);
  static const Color info = Color(0xFF1976D2);

  // Supporting Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey800 = Color(0xFF424242);

  // Neutral Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFD32F2F);

  // Gradient Colors
  static const List<Color> backgroundGradient = [
    Color(0xFFE8F5E9),
    Color(0xFFC8E6C9),
  ];

  // Background Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGreen, secondaryGreen],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [white, Color(0xFFF8F9FA)],
  );

  // Card and Surface Colors
  static Color cardBackground = white.withOpacity(0.96);
  static Color appBarBackground = white.withOpacity(0.85);
  static Color switchTileBackground = white.withOpacity(0.09);

  // Divider Colors
  static Color dividerColor = Colors.green.shade200;

  // Helper methods for dynamic colors
  static Color getCardBackground([double opacity = 0.96]) =>
      white.withOpacity(opacity);
  static Color getAppBarBackground([double opacity = 0.85]) =>
      white.withOpacity(opacity);
  static Color getSwitchTileBackground([double opacity = 0.09]) =>
      white.withOpacity(opacity);
}
