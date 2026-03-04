import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

extension ThemeExtensions on BuildContext {
  // Quick access to theme
  ThemeData get theme => Theme.of(this);

  // Quick access to color scheme
  ColorScheme get colors => Theme.of(this).colorScheme;

  // Quick access to text styles
  TextTheme get textStyles => Theme.of(this).textTheme;

  // Custom gradient decoration
  BoxDecoration get backgroundGradient => const BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.backgroundGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );

  // Common card decoration
  BoxDecoration get cardDecoration => BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      );
}
