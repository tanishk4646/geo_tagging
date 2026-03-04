import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/notification_provider.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifProv = context.watch<NotificationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Notifications",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade700,
        elevation: 2,
        actions: [
          if (notifProv.notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever, color: Colors.white),
              tooltip: "Clear all notifications",
              onPressed: () {
                notifProv.clearNotifications();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("✅ All notifications cleared")),
                );
              },
            )
        ],
      ),
      body: notifProv.notifications.isEmpty
          ? const Center(
              child: Text(
                "No notifications yet 📭",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(10),
              itemCount: notifProv.notifications.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final notif = notifProv.notifications[index];
                return ListTile(
                  leading: const Icon(Icons.notifications_active,
                      color: Colors.green),
                  title: Text(
                    notif,
                    style: const TextStyle(fontSize: 15),
                  ),
                );
              },
            ),
    );
  }
}
