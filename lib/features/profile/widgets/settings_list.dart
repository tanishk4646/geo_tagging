import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsList extends StatelessWidget {
  final VoidCallback onSync;
  final VoidCallback onLogout;
  final VoidCallback onOpenSettings;
  final VoidCallback onClearCache;

  const SettingsList({
    super.key,
    required this.onSync,
    required this.onLogout,
    required this.onOpenSettings,
    required this.onClearCache,
  });

  @override
  Widget build(BuildContext context) {
    final primaryGreen = const Color(0xFF2E7D32);
    final secondaryGreen = const Color(0xFF66BB6A);
    final accentYellow = const Color(0xFFFBC02D);
    final errorRed = const Color(0xFFD32F2F);
    final buttonRadius = BorderRadius.circular(20);

    Widget buildButton({
      required IconData icon,
      required String label,
      required VoidCallback onPressed,
      required Color background,
      required String tooltip,
    }) {
      return Tooltip(
        message: tooltip,
        child: ElevatedButton.icon(
          icon: Icon(icon, color: Colors.white),
          label: Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: background,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: buttonRadius),
            elevation: 8,
            shadowColor: background.withOpacity(0.6),
            padding: const EdgeInsets.symmetric(vertical: 14),
            animationDuration: const Duration(milliseconds: 300),
          ),
          onPressed: onPressed,
        ),
      );
    }

    return Column(
      children: [
        buildButton(
          icon: Icons.sync,
          label: "Manual Sync",
          onPressed: onSync,
          background: secondaryGreen,
          tooltip: "Click to sync data with the server",
        ),
        const SizedBox(height: 16),
        buildButton(
          icon: Icons.cleaning_services,
          label: "Clear Cache",
          onPressed: onClearCache,
          background: accentYellow,
          tooltip: "Clear local cached data",
        ),
        const SizedBox(height: 16),
        buildButton(
          icon: Icons.settings,
          label: "Open Settings",
          onPressed: onOpenSettings,
          background: primaryGreen,
          tooltip: "Configure app preferences",
        ),
        const SizedBox(height: 16),
        buildButton(
          icon: Icons.logout,
          label: "Logout",
          onPressed: onLogout,
          background: errorRed,
          tooltip: "Sign out of your account",
        ),
      ],
    );
  }
}
