
import 'package:flutter/foundation.dart';

class NotificationProvider extends ChangeNotifier {
  final List<String> _notifications = [];

  // Use a private field to track enabled status
  bool _enabled = false;

  List<String> get notifications => List.unmodifiable(_notifications);

  // Return the actual enabled status
  bool get enabled => _enabled;

  void addNotification(String message) {
    _notifications.insert(0, "${DateTime.now().toLocal()} - $message");
    notifyListeners();
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  // Toggle the enabled status
  void toggle(bool value) {
    _enabled = value;
    notifyListeners();
  }
}
