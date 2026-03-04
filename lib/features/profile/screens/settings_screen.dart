import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:geo_tagging/features/profile/controllers/settings_controller.dart';
import 'package:geo_tagging/core/theme/app_colors.dart';
import 'package:geo_tagging/core/theme/app_text_styles.dart';
import 'package:geo_tagging/core/theme/theme_extensions.dart';
import '../../../core/services/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<dynamic> _activeDevices = [];
  bool _isLoadingDevices = false;

  @override
  void initState() {
    super.initState();
    _loadActiveDevices();
  }


  Future<void> _loadActiveDevices() async {
    setState(() => _isLoadingDevices = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.fetchActiveDevices().catchError((_) => false);

    if (success) {
      final devices = auth.activeDevices ?? [];
      debugPrint('🔌 Active devices from backend: $devices');
      setState(() => _activeDevices = devices);
    } else {
      setState(() => _activeDevices = []);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load active devices')),
        );
      }
    }
    if (mounted) setState(() => _isLoadingDevices = false);
  }


  @override
  Widget build(BuildContext context) {
    final controller = SettingsController(context);

    /// *** CHANGE: Obtain AuthProvider instance here once ***
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Settings", style: AppTextStyles.appBarTitle),
        elevation: 2,
        backgroundColor: AppColors.appBarBackground,
        iconTheme: const IconThemeData(color: AppColors.primaryGreen),
        centerTitle: true,
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
        decoration: context.backgroundGradient,
        child: ListView(
          padding: const EdgeInsets.only(
              top: kToolbarHeight + 24, left: 16, right: 16, bottom: 24),
          children: [
            // Account Section
            _animatedSection(_sectionTitle("🔐 My Account")),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.person,
              "Edit Profile",
              onTap: () => controller.goToEditProfile(),
            )),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.lock,
              "Change Password",
              onTap: () => controller.goToChangePassword(),
            )),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.photo_camera,
              "Change/Upload Photo",
              onTap: () => controller.goToChangePhoto(),
            )),
            const SizedBox(height: 24),

            // Devices Section
            _animatedSection(_sectionTitle("🔌 Devices")),
            const SizedBox(height: 8),
            // _animatedTile(_settingsTile(
            //   Icons.logout,
            //   "Logout",
            //   iconColor: AppColors.errorRed,
            //   textColor: AppColors.errorRed,
            //   onTap: () => _confirmLogout(context as AuthProvider),
            // )),
            /// *** CHANGE: pass auth instance to confirm logout methods ***
            _animatedTile(_settingsTile(
              Icons.logout,
              "Logout",
              iconColor: AppColors.errorRed,
              textColor: AppColors.errorRed,
              onTap: () => _confirmLogout(auth),
            )),
            // const SizedBox(height: 8),
            // _animatedTile(_settingsTile(
            //   Icons.logout,
            //   "Logout from All Devices",
            //   iconColor: AppColors.errorRed,
            //   textColor: AppColors.errorRed,
            //   //const SizedBox(height: 8),
            //   onTap: () => _confirmLogoutAllDevices(context as AuthProvider),
            // )),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.logout,
              "Logout from All Devices",
              iconColor: AppColors.errorRed,
              textColor: AppColors.errorRed,
              onTap: () => _confirmLogoutAllDevices(auth),
            )),
            _animatedTile(_settingsTile(
              Icons.person_off,
              "Deactivate Account",
              iconColor: AppColors.errorRed,
              textColor: AppColors.errorRed,
              onTap: () => _confirmDeactivateAccount(context),
            )),
            const SizedBox(height: 16),

            // Active Devices List
            _divider(),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text("Active Devices", style: AppTextStyles.sectionTitle),
            ),
            const SizedBox(height: 12),
            if (_isLoadingDevices)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_activeDevices.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Text(
                    'No active devices found.',
                    style: AppTextStyles.bodyText,
                  ),
                ),
              )
            else
              ..._activeDevices.map((device) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildDeviceTile(device),
                  )),
            const SizedBox(height: 16),

            // // Preferences Section
            // _divider(),
            // const SizedBox(height: 24),
            // _animatedSection(_sectionTitle("🎨 Preferences")),
            // const SizedBox(height: 8),
            // _animatedTile(_buildSwitchTile(
            //   icon: Icons.dark_mode,
            //   iconColor: AppColors.primaryGreen,
            //   title: "Dark Mode",
            //   value: false,
            //   onChanged: (val) {},
            //   activeColor: AppColors.lightGreen,
            // )),
            // const SizedBox(height: 8),
            // _animatedTile(_buildSwitchTile(
            //   icon: Icons.notifications,
            //   iconColor: AppColors.warningYellow,
            //   title: "Notifications",
            //   value: controller.notificationsEnabled,
            //   onChanged: controller.toggleNotifications,
            //   activeColor: AppColors.warningYellow,
            // )),
            // const SizedBox(height: 8),
            // _animatedTile(_settingsTile(
            //   Icons.language,
            //   "Language",
            //   subtitle: "English",
            //   onTap: () => controller.goToLanguage(),
            // )),
            // const SizedBox(height: 24),

            // Data & Sync Section
            _divider(),
            const SizedBox(height: 24),
            _animatedSection(_sectionTitle("🔄 Data & Sync")),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.sync,
              "Sync Now",
              onTap: () => controller.syncNow(),
            )),
            const SizedBox(height: 8),
            _animatedTile(_buildSwitchTile(
              icon: Icons.autorenew,
              iconColor: AppColors.primaryGreen,
              title: "Background Sync",
              value: controller.backgroundSync,
              onChanged: controller.toggleBackgroundSync,
              activeColor: AppColors.lightGreen,
            )),
            const SizedBox(height: 24),

            // Support & Help Section
            _divider(),
            const SizedBox(height: 24),
            _animatedSection(_sectionTitle("🛠️ Support & Help")),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.help_outline,
              "FAQ / Help",
              onTap: () => controller.goToHelpandsupportscreen(),
            )),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.support_agent,
              "Contact Support",
              onTap: controller.goToContactandsupport,
            )),
            // const SizedBox(height: 8),
            // _animatedTile(_settingsTile(
            //   Icons.feedback,
            //   "Feedback Form",
            //   onTap: controller.goToFeedbackScreen,
            // )),
            const SizedBox(height: 24),

            // App Info Section
            _divider(),
            const SizedBox(height: 24),
            _animatedSection(_sectionTitle("ℹ️ App Info")),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.info,
              "App Version",
              subtitle: "v1.0.0",
              onTap: controller.goToAppVersionScreen,
            )),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.description,
              "Terms & Conditions",
              onTap: controller.goToTermsansCondition,
            )),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.privacy_tip,
              "Privacy Policy",
              onTap: controller.goToPrivacyPolicy,
            )),
            const SizedBox(height: 8),
            _animatedTile(_settingsTile(
              Icons.info_outline,
              "About",
              onTap: controller.goToAboutScreen,
            )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceTile(dynamic device) {
    // device is Map<String, dynamic> from backend
    final map = device as Map<String, dynamic>;

    final deviceName = (map['device_name']?.toString().trim().isNotEmpty ?? false)
        ? map['device_name'].toString()
        : 'Unknown device';

    final deviceId = (map['device_id']?.toString().trim().isNotEmpty ?? false)
        ? map['device_id'].toString()
        : 'Unknown ID';

    final isCurrent = map['is_current'] == true;

    DateTime? lastUsed;
    if (map['last_used_at'] != null &&
        map['last_used_at'].toString().isNotEmpty) {
      try {
        lastUsed = DateTime.parse(map['last_used_at'].toString());
      } catch (_) {}
    }

    String lastUsedText;
    if (lastUsed != null) {
      lastUsedText =
      'Last used: ${DateFormat('yMMMd • HH:mm').format(lastUsed)}';
    } else {
      lastUsedText = 'Last used: Unknown time';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrent
            ? AppColors.primaryGreen.withOpacity(0.06)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent ? AppColors.primaryGreen : AppColors.grey200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isCurrent ? Icons.phone_android : Icons.devices,
              color: AppColors.primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        deviceName,
                        style: AppTextStyles.tileTitle.copyWith(fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCurrent)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'This device',
                          style: AppTextStyles.tileSubtitle.copyWith(
                            fontSize: 10,
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'ID: $deviceId',
                  style: AppTextStyles.tileSubtitle.copyWith(
                    fontSize: 11,
                    color: AppColors.grey600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  lastUsedText,
                  style: AppTextStyles.tileSubtitle.copyWith(
                    fontSize: 11,
                    color: AppColors.grey600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Future<void> _confirmLogout(AuthProvider auth) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content:
            const Text('Are you sure you want to logout from this device?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Logout')),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await auth.logoutCurrentSession();
      if (success) {
        Navigator.of(context).pushReplacementNamed('/login');
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Logout failed')));
      }
    }
  }

  Future<void> _confirmLogoutAllDevices(AuthProvider auth) async {
    final confirmedAll = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout from All Devices'),
        content:
            const Text('Are you sure you want to logout from all devices?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Logout All')),
        ],
      ),
    );

    if (confirmedAll == true && mounted) {
      final successAll = await auth.logoutAllSessions();
      if (successAll) {
        Navigator.of(context).pushReplacementNamed('/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logout all devices failed')));
      }
    }
  }

  void _confirmDeactivateAccount(BuildContext context) {
    // Navigate directly to deactivate account screen
    Navigator.of(context).pushNamed('/deactivate-account');
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        text,
        style: AppTextStyles.sectionTitle,
      ),
    );
  }

  Widget _divider() => Divider(
        color: AppColors.dividerColor,
        thickness: 1,
        height: 1,
      );

  Widget _settingsTile(
    IconData icon,
    String title, {
    String? subtitle,
    Color iconColor = AppColors.primaryGreen,
    Color textColor = AppColors.textPrimary,
    VoidCallback? onTap,
  }) {
    return Card(
      color: AppColors.cardBackground,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(icon, color: iconColor, size: 26),
        title: Text(
          title,
          style: textColor == AppColors.errorRed
              ? AppTextStyles.errorText
              : AppTextStyles.tileTitle,
        ),
        subtitle: subtitle != null
            ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(subtitle, style: AppTextStyles.tileSubtitle),
              )
            : null,
        onTap: onTap,
        trailing: onTap != null
            ? const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.lightGreen,
              )
            : null,
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color activeColor,
  }) {
    return Card(
      color: AppColors.switchTileBackground,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        secondary: Icon(icon, color: iconColor, size: 26),
        title: Text(title, style: AppTextStyles.switchTitle),
        value: value,
        onChanged: onChanged,
        activeColor: activeColor,
        inactiveThumbColor: Colors.grey.shade200,
      ),
    );
  }

  Widget _animatedTile(Widget child) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: child,
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Widget _animatedSection(Widget child) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 550),
      child: child,
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(-0.5, 0),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
    );
  }
}
