import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _emailNotifications = true;
  bool _pushNotifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Notifications",
            style: GoogleFonts.poppins(
                color: const Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white.withOpacity(0.92),
        iconTheme: const IconThemeData(color: Color(0xFF2E7D32)),
      ),
      body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
          colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            SwitchListTile(
              value: _emailNotifications,
              title: Text("Email Notifications", style: GoogleFonts.poppins()),
              onChanged: (value) {
                setState(() {
                  _emailNotifications = value;
                  // TODO: Integrate backend toggle for email notifications
                });
              },
              activeColor: const Color(0xFF66BB6A),
              secondary: const Icon(Icons.email),
            ),
            SwitchListTile(
              value: _pushNotifications,
              title: Text("Push Notifications", style: GoogleFonts.poppins()),
              onChanged: (value) {
                setState(() {
                  _pushNotifications = value;
                  // TODO: Integrate backend toggle for push notifications
                });
              },
              activeColor: const Color(0xFF66BB6A),
              secondary: const Icon(Icons.notifications_active),
            ),
          ],
        ),
      ),
    );
  }
}
