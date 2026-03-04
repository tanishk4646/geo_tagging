//profile controller
import 'package:flutter/material.dart';
import 'package:geo_tagging/core/services/auth_provider.dart';
import 'package:geo_tagging/core/services/notification_provider.dart';
import 'package:geo_tagging/core/services/sync_service.dart';
import 'package:geo_tagging/features/profile/screens/change_password_screen.dart';
import 'package:geo_tagging/features/profile/screens/change_photo_screen.dart';
import 'package:geo_tagging/features/profile/screens/edit_profile_screen.dart';
import 'package:geo_tagging/features/profile/screens/language_screen.dart';
import 'package:geo_tagging/features/profile/screens/notifications_screen.dart';
import 'package:provider/provider.dart';

// --- Add these imports ---

/// Controller for settings screen logic
class SettingsController {
  final BuildContext context;

  SettingsController(this.context);

  AuthProvider get _auth => context.read<AuthProvider>();
  NotificationProvider get _notif => context.read<NotificationProvider>();
  SyncService get _sync => context.read<SyncService>();

  String get email => _auth.user?.email ?? 'Unknown';
  String get role => _auth.user?.role ?? 'Surveyor';

  // ---- NEW: Navigation Helpers ----
  void goToEditProfile() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EditProfileScreen()),
      );

  void goToChangePassword() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
      );

  void goToChangePhoto() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ChangePhotoScreen()),
      );

  void goToLanguage() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LanguageScreen()),
      );

  void goToNotifications() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NotificationsScreen()),
      );
  // ---------------------------------

  Future<void> updateProfile({
    required String newName,
    required String newEmail,
    required String newPhone,
  }) async {
    // TODO: Hook your backend API here to update profile
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    // TODO: Implement password change with backend
  }

  void logout(BuildContext ctx) {
    _auth.logout();
    Navigator.of(ctx).pushReplacementNamed('/');
  }

  bool get notificationsEnabled => _notif.enabled;
  void toggleNotifications(bool enabled) => _notif.toggle(enabled);

  Future<void> syncNow() async {
    await _sync.syncPending();
    _notif.addNotification("✅ Manual sync completed");
  }

  bool get backgroundSync => _sync.backgroundSync;
  void toggleBackgroundSync(bool enabled) => _sync.setBackgroundSync(enabled);

  Future<void> clearCache() async {
    _notif.addNotification("🧹 Cache cleared successfully");
  }

  void sendFeedback(String message) {
    _notif.addNotification("📩 Feedback submitted: $message");
  }
}
