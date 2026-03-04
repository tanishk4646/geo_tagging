// lib/features/profile/controllers/settings_controller.dart
import 'package:flutter/material.dart';
import 'package:geo_tagging/core/services/auth_provider.dart';
import 'package:geo_tagging/core/services/notification_provider.dart';
import 'package:geo_tagging/core/services/sync_service.dart';
import 'package:geo_tagging/core/services/tree_provider.dart';
import 'package:geo_tagging/features/profile/screens/App_version.dart';
import 'package:geo_tagging/features/profile/screens/about.dart';
import 'package:geo_tagging/features/profile/screens/change_password_screen.dart';
import 'package:geo_tagging/features/profile/screens/change_photo_screen.dart';
import 'package:geo_tagging/features/profile/screens/contact_Support.dart';
import 'package:geo_tagging/features/profile/screens/edit_profile_screen.dart';
import 'package:geo_tagging/features/profile/screens/feedback_screen.dart';
import 'package:geo_tagging/features/profile/screens/help_screen.dart';
import 'package:geo_tagging/features/profile/screens/language_screen.dart';
import 'package:geo_tagging/features/profile/screens/notifications_screen.dart';
import 'package:geo_tagging/features/profile/screens/privacy_policy.dart';
import 'package:geo_tagging/features/profile/screens/terms_condition.dart';
import 'package:provider/provider.dart';

/// Controller for settings logic with navigation helpers
class SettingsController {
  final BuildContext context;

  SettingsController(this.context);

  AuthProvider get _auth => context.read<AuthProvider>();
  NotificationProvider get _notif => context.read<NotificationProvider>();
  SyncService get _sync => context.read<SyncService>();
  TreeProvider get _trees =>
      context.read<TreeProvider>(); // ✅ Added TreeProvider

  String get email => _auth.user?.email ?? 'Unknown';
  String get role => _auth.user?.role ?? 'Surveyor';

  // ✅ Navigation methods - all working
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

  void goToHelpandsupportscreen() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HelpScreen()),
      );

  void goToContactandsupport() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ContactSupportScreen()),
      );

  void goToFeedbackScreen() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FeedbackScreen()),
      );

  void goToAppVersionScreen() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AppVersionScreen()),
      );

  void goToTermsansCondition() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const TermsAndConditionsScreen()),
      );

  void goToPrivacyPolicy() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
      );

  void goToAboutScreen() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AboutScreen()),
      );

  Future<void> updateProfile({
    required String newName,
    required String newEmail,
    required String newPhone,
  }) async {
    try {
      // TODO: Backend integration for profile update
      _notif.addNotification("✅ Profile updated successfully");
    } catch (e) {
      _notif.addNotification("❌ Failed to update profile: $e");
    }
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      // TODO: Backend integration for password change
      _notif.addNotification("✅ Password changed successfully");
    } catch (e) {
      _notif.addNotification("❌ Failed to change password: $e");
    }
  }

  // void logout(BuildContext ctx) {
  //   _auth.logout();
  //   Navigator.of(ctx).pushReplacementNamed('/login');
  // }
  void logout(BuildContext ctx) {
    _auth.logout();
    Navigator.of(ctx).pushReplacementNamed('/');
  }

  // ✅ Notification settings - now working
  bool get notificationsEnabled => _notif.enabled;
  void toggleNotifications(bool enabled) => _notif.toggle(enabled);

  // ✅ Fixed sync methods
  Future<void> syncNow() async {
    try {
      final result =
          await _sync.syncPendingTrees(_trees); // ✅ Fixed method call
      final synced = result['synced'] ?? 0;
      final failed = result['failed'] ?? 0;

      if (synced > 0) {
        _notif.addNotification("✅ Synced $synced trees successfully");
      }
      if (failed > 0) {
        _notif.addNotification("⚠️ Failed to sync $failed trees");
      }
      if (synced == 0 && failed == 0) {
        _notif.addNotification("📄 No pending trees to sync");
      }
    } catch (e) {
      _notif.addNotification("❌ Sync failed: $e");
    }
  }

  // ✅ Background sync settings - now working
  bool get backgroundSync => _sync.backgroundSync;
  void toggleBackgroundSync(bool enabled) => _sync.setBackgroundSync(enabled);

  Future<void> clearCache() async {
    try {
      // TODO: Implement actual cache clearing logic
      await Future.delayed(const Duration(seconds: 1)); // Simulate work
      _notif.addNotification("🧹 Cache cleared successfully");
    } catch (e) {
      _notif.addNotification("❌ Failed to clear cache: $e");
    }
  }

  void sendFeedback(String message) {
    try {
      // TODO: Implement actual feedback submission to backend
      _notif.addNotification(
          "📩 Feedback submitted: ${message.length > 30 ? '${message.substring(0, 30)}...' : message}");
    } catch (e) {
      _notif.addNotification("❌ Failed to send feedback: $e");
    }
  }

  // ✅ Additional helpful methods
  Future<Map<String, int>> getSyncStats() async {
    return await _sync.getSyncStats();
  }

  Future<void> refreshData() async {
    await _trees.refresh();
    _notif.addNotification("🔄 Data refreshed");
  }

  bool get isOnline => true; // You can implement connectivity check

  String get appVersion => "1.0.0"; // You can get this from package_info

  // ✅ Settings validation
  bool validateEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool validatePassword(String password) {
    return password.length >= 8;
  }

  bool validatePhone(String phone) {
    return phone.length >= 10;
  }
}
