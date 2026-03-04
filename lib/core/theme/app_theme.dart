
import 'package:flutter/material.dart';
import 'package:geo_tagging/core/theme/app_colors.dart';
import 'package:geo_tagging/core/theme/app_text_styles.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // Color Scheme
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        brightness: Brightness.light,
        primary: AppColors.primaryGreen,
        secondary: AppColors.lightGreen,
        surface: AppColors.white,
        background: AppColors.backgroundGreen,
        error: AppColors.errorRed,
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        elevation: 2,
        backgroundColor: AppColors.appBarBackground,
        iconTheme: const IconThemeData(color: AppColors.primaryGreen),
        titleTextStyle: AppTextStyles.appBarTitle,
        centerTitle: true,
      ),

      // Text Theme
      textTheme: TextTheme(
        headlineLarge: AppTextStyles.sectionTitle,
        titleLarge: AppTextStyles.tileTitle,
        titleMedium: AppTextStyles.switchTitle,
        bodyLarge: AppTextStyles.bodyText,
        bodyMedium: AppTextStyles.tileSubtitle,
        labelLarge: AppTextStyles.buttonText,
      ),

      // Card Theme
      cardTheme: CardTheme(
        color: AppColors.cardBackground,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),

      // List Tile Theme
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.primaryGreen,
        textColor: AppColors.textPrimary,
        titleTextStyle: AppTextStyles.tileTitle,
        subtitleTextStyle: AppTextStyles.tileSubtitle,
      ),

      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return AppColors.lightGreen;
          }
          return Colors.grey.shade200;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return AppColors.lightGreen.withOpacity(0.5);
          }
          return Colors.grey.shade300;
        }),
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: AppColors.dividerColor,
        thickness: 1,
      ),

      // Icon Theme
      iconTheme: const IconThemeData(
        color: AppColors.primaryGreen,
      ),
    );
  }

  // You can also create a dark theme following the same pattern
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        brightness: Brightness.dark,
      ),
      // Add dark theme customizations here
    );
  }
}
