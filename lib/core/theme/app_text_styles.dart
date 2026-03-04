import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  // App Bar Title
  static TextStyle appBarTitle = GoogleFonts.poppins(
    color: AppColors.primaryGreen,
    fontWeight: FontWeight.bold,
    fontSize: 20,
  );

  // Section Titles (🔐 My Account, etc.)
  static TextStyle sectionTitle = GoogleFonts.poppins(
    fontWeight: FontWeight.w800,
    fontSize: 17,
    letterSpacing: 0.6,
    color: AppColors.primaryGreen,
  );

  // Settings Tile Title
  static TextStyle tileTitle = GoogleFonts.poppins(
    color: AppColors.textPrimary,
    fontWeight: FontWeight.w600,
    fontSize: 16,
  );

  // Settings Tile Subtitle
  static TextStyle tileSubtitle = GoogleFonts.poppins(
    color: Colors.green.shade700,
    fontSize: 12,
  );

  // Switch Tile Title
  static TextStyle switchTitle = GoogleFonts.poppins(
    color: AppColors.primaryGreen,
    fontWeight: FontWeight.w500,
    fontSize: 16,
  );

  // Error Text (for logout)
  static TextStyle errorText = GoogleFonts.poppins(
    color: AppColors.errorRed,
    fontWeight: FontWeight.w600,
    fontSize: 16,
  );

  // Body Text
  static TextStyle bodyText = GoogleFonts.poppins(
    color: AppColors.textPrimary,
    fontSize: 14,
  );

  // Button Text
  static TextStyle buttonText = GoogleFonts.poppins(
    fontWeight: FontWeight.w600,
    fontSize: 16,
  );
}
