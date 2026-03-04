//mayur moodify ui
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QuickStats extends StatelessWidget {
  final int totalTrees;
  final int pending;
  final int rejected;

  const QuickStats({
    super.key,
    required this.totalTrees,
    required this.pending,
    required this.rejected,
  });

  Widget _buildStatCard(String title, int value, Color color, IconData icon) {
    return Expanded(
      child: Card(
        elevation: 6,
        shadowColor: color.withOpacity(0.3),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, color.withOpacity(0.1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 38, color: color),
              const SizedBox(height: 16),
              Text(
                "$value",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildStatCard("Trees Captured", totalTrees, Colors.green, Icons.park),
        _buildStatCard("Pending", pending, Colors.orange, Icons.schedule),
        _buildStatCard("Rejected", rejected, Colors.red, Icons.cancel),
      ],
    );
  }
}
