

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geo_tagging/features/profile/screens/help_screen.dart';
import 'package:geo_tagging/features/profile/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/services/auth_provider.dart';
import '../../../core/services/notification_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../notifications/screens/notification_screen.dart';
import '../../tree_capture/screens/capture_tree_screen.dart';
import '../../tree_list/screens/tree_list_screen.dart';
import '../../map/screens/map_all_trees_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../admin/screens/admin_review_screen.dart';

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import '../../../core/services/analytics_service.dart';
import '../../../data/models/analytics_models.dart';



import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_heatmap/flutter_map_heatmap.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_heatmap/flutter_map_heatmap.dart';
import 'package:latlong2/latlong.dart';

class ClearModernHomeScreen extends StatefulWidget {
  const ClearModernHomeScreen({super.key});

  @override
  State<ClearModernHomeScreen> createState() => _ClearModernHomeScreenState();
}

class _ClearModernHomeScreenState extends State<ClearModernHomeScreen>
    with TickerProviderStateMixin {
  // Animation Controllers
  AnimationController? _animationController;
  AnimationController? _profileController;
  Animation<double>? _fadeAnimation;
  Animation<double>? _profileAnimation;
  PageController? _pageController;

  // State Variables
  int _currentIndex = 0;
  bool _isProfileExpanded = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    try {
      _animationController = AnimationController(
        duration: const Duration(milliseconds: 1000),
        vsync: this,
      );

      _profileController = AnimationController(
        duration: const Duration(milliseconds: 300),
        vsync: this,
      );

      if (_animationController != null) {
        _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
              parent: _animationController!, curve: Curves.easeInOut),
        );
      }

      if (_profileController != null) {
        _profileAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _profileController!, curve: Curves.easeInOut),
        );
      }

      _pageController = PageController();

      setState(() {
        _isInitialized = true;
      });

      _animationController?.forward();
    } catch (e) {
      print('Error initializing controllers: $e');
      setState(() {
        _isInitialized = true;
      });
    }
  }

  void _toggleProfile() {
    if (!_isInitialized || _profileController == null) return;

    setState(() {
      _isProfileExpanded = !_isProfileExpanded;
    });

    if (_isProfileExpanded) {
      _profileController?.forward();
    } else {
      _profileController?.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Loading State
    if (!_isInitialized ||
        _fadeAnimation == null ||
        _profileAnimation == null) {
      return Scaffold(
        backgroundColor: AppColors.grey50,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryGreen),
        ),
      );
    }

    final auth = context.watch<AuthProvider>();
    final role = auth.user?.role ?? 'surveyor';
    final screens = _getScreens(role);

    return Scaffold(
      backgroundColor: AppColors.grey50,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation!,
          child: Column(
            children: [
              // Enhanced Header Section
              _buildEnhancedHeader(context, auth, role),

              // Main Content Area
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  children: screens,
                ),
              ),

              // Bottom Navigation
              _buildModernNavigationBar(role, screens.length),
            ],
          ),
        ),
      ),
    );
  }

  /// Enhanced Header with Collapsible Profile Section
  Widget _buildEnhancedHeader(
      BuildContext context, AuthProvider auth, String role) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Profile Section
          _buildProfileSection(context, auth, role),

          // Collapsible Stats Section
          if (_profileAnimation != null)
            AnimatedBuilder(
              animation: _profileAnimation!,
              builder: (context, child) {
                return ClipRect(
                  child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: _profileAnimation!.value,
                    child: _buildStatsSection(),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  /// Profile Information Section
  Widget _buildProfileSection(
      BuildContext context, AuthProvider auth, String role) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // User Avatar with Status
          _buildUserAvatar(context, auth),
          const SizedBox(width: 16),

          // Welcome Text and Role Badge
          Expanded(
            child: _buildWelcomeSection(auth, role),
          ),

          // Notification Button
          _buildNotificationButton(context),
        ],
      ),
    );
  }

  /// Enhanced User Avatar with Status Indicator
  Widget _buildUserAvatar(BuildContext context, AuthProvider auth) {
    return Stack(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EnhancedProfileScreen()),
            ),
            child: Center(
              child: Text(
                (auth.user?.name?.isNotEmpty == true)
                    ? auth.user!.name!.substring(0, 1).toUpperCase()
                    : 'U',
                style: AppTextStyles.appBarTitle.copyWith(fontSize: 24),
              ),
            ),
          ),
        ),
        // Online Status Indicator
        Positioned(
          bottom: 2,
          right: 2,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 2),
            ),
            child: const Icon(
              Icons.check,
              color: AppColors.white,
              size: 10,
            ),
          ),
        ),
      ],
    );
  }

  /// Welcome Text and User Information
  Widget _buildWelcomeSection(AuthProvider auth, String role) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Greeting with Icon
        Row(
          children: [
            Text(
              _getGreeting(),
              style: AppTextStyles.tileSubtitle.copyWith(
                color: AppColors.white.withOpacity(0.9),
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              _getGreetingIcon(),
              color: AppColors.white.withOpacity(0.8),
              size: 16,
            ),
          ],
        ),

        // User Name
        Text(
          auth.user?.name ?? 'Tree Surveyor',
          style: AppTextStyles.sectionTitle.copyWith(
            color: AppColors.white,
            fontSize: 22,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // Role Badge and Expand Button
        Row(
          children: [
            _buildRoleBadge(role),
            const SizedBox(width: 8),
            _buildExpandButton(),
          ],
        ),
      ],
    );
  }

  /// Role Badge Widget
  Widget _buildRoleBadge(String role) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            role == 'surveyor' ? Icons.eco : Icons.admin_panel_settings,
            color: AppColors.white,
            size: 12,
          ),
          const SizedBox(width: 4),
          Text(
            role == 'surveyor' ? 'Field Surveyor' : 'Administrator',
            style: AppTextStyles.tileSubtitle.copyWith(
              color: AppColors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Profile Expand/Collapse Button
  Widget _buildExpandButton() {
    return GestureDetector(
      onTap: _toggleProfile,
      child: AnimatedRotation(
        turns: _isProfileExpanded ? 0.5 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.white,
            size: 16,
          ),
        ),
      ),
    );
  }

  /// Enhanced Notification Button
  Widget _buildNotificationButton(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, notifProv, _) {
        final count = notifProv.notifications.length;
        return Container(
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationScreen()),
                ),
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: AppColors.white,
                  size: 24,
                ),
              ),
              if (count > 0) _buildNotificationBadge(count),
            ],
          ),
        );
      },
    );
  }

  /// Notification Count Badge
  Widget _buildNotificationBadge(int count) {
    return Positioned(
      right: 6,
      top: 6,
      child: Container(
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(9),
          boxShadow: [
            BoxShadow(
              color: AppColors.error.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            count > 99 ? '99+' : '$count',
            style: AppTextStyles.tileSubtitle.copyWith(
              color: AppColors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  /// Collapsible Statistics Section
  Widget _buildStatsSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        children: [
          // Divider
          Container(
            width: 40,
            height: 3,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Performance Stats Container
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                // Stats Header
                Row(
                  children: [
                    const Icon(
                      Icons.analytics,
                      color: AppColors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Today\'s Performance',
                      style: AppTextStyles.switchTitle.copyWith(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'ACTIVE',
                        style: AppTextStyles.tileSubtitle.copyWith(
                          color: AppColors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Stats Grid
                Row(
                  children: [
                    Expanded(
                        child: _buildStatItem(
                            'Trees Captured', '12', Icons.camera_alt)),
                    _buildVerticalDivider(),
                    Expanded(
                        child: _buildStatItem(
                            'GPS Accuracy', '98.5%', Icons.gps_fixed)),
                    _buildVerticalDivider(),
                    Expanded(
                        child: _buildStatItem(
                            'Sync Pending', '3', Icons.sync_problem,
                            textColor: AppColors.warning)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Individual Stat Item Widget
  Widget _buildStatItem(String label, String value, IconData icon,
      {Color textColor = AppColors.white}) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: textColor, size: 20),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTextStyles.tileTitle.copyWith(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.tileSubtitle.copyWith(
            color: textColor.withOpacity(0.8),
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Vertical Divider for Stats
  Widget _buildVerticalDivider() {
    return Container(
      width: 1,
      height: 50,
      color: AppColors.white.withOpacity(0.3),
      margin: const EdgeInsets.symmetric(horizontal: 12),
    );
  }

  /// Modern Bottom Navigation Bar
  Widget _buildModernNavigationBar(String role, int screenCount) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: context.cardDecoration,
      child: Row(
        children: [
          // Trees Tab
          Expanded(
            child: _buildNavButton(
              icon: Icons.forest,
              label: 'Trees',
              isActive: _currentIndex == 0,
              onTap: () => _navigateToPage(0),
            ),
          ),

          // Map Tab
          Expanded(
            child: _buildNavButton(
              icon: Icons.map_outlined,
              label: 'Map',
              isActive: _currentIndex == 1,
              onTap: () => _navigateToPage(1),
            ),
          ),

          // Central Capture Button
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: _buildCenterCaptureButton(),
          ),

          // Analytics/Admin Tab
          if (role == 'surveyor') ...[
            Expanded(
              child: _buildNavButton(
                icon: Icons.analytics_outlined,
                label: 'Analytics',
                isActive: _currentIndex == 2,
                onTap: () => _navigateToPage(2),
              ),
            ),
          ] else ...[
            const Expanded(child: SizedBox()),
          ],

          // Settings Tab
          Expanded(
            child: _buildNavButton(
              icon: Icons.settings_outlined,
              label: 'Settings',
              isActive: false,
              onTap: _showSettingsDialog,
            ),
          ),
        ],
      ),
    );
  }

  /// Navigation Button Widget
  Widget _buildNavButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primaryGreen.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primaryGreen : AppColors.grey300,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isActive ? AppColors.white : AppColors.grey600,
                size: 20,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.tileSubtitle.copyWith(
                color: isActive ? AppColors.primaryGreen : AppColors.grey600,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// Central Capture Tree Button
  Widget _buildCenterCaptureButton() {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: AppColors.primaryGreen.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CaptureTreeScreen()),
          ),
          borderRadius: BorderRadius.circular(35),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_a_photo,
                color: AppColors.white,
                size: 28,
              ),
              const SizedBox(height: 2),
              Text(
                'Capture',
                style: AppTextStyles.tileSubtitle.copyWith(
                  color: AppColors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Settings Bottom Sheet Dialog
  void _showSettingsDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Quick Settings',
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildSettingItem('Profile Settings', Icons.person, () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const EnhancedProfileScreen()),
                    );
                  }),
                  _buildSettingItem('Sync Data', Icons.sync, () {
                    Navigator.pop(context);
                    _showSyncDialog();
                  }),
                  // _buildSettingItem('App Settings', Icons.settings, () {
                  //   Navigator.pop(context);
                  //   Navigator.pushNamed(context, '/SettingsScreen');
                  // }),
                  // _buildSettingItem('Help & Support', Icons.help, () {
                  //   Navigator.pop(context);
                  //   Navigator.pushNamed(context, '/HelpScreen');
                  // }),
                  _buildSettingItem('App Settings', Icons.settings, () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  }),

                  _buildSettingItem('Help & Support', Icons.help, () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const HelpScreen()),
                    );
                  }),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Settings Dialog Item
  Widget _buildSettingItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primaryGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primaryGreen, size: 20),
      ),
      title: Text(title, style: AppTextStyles.tileTitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  /// Sync Data Confirmation Dialog
  void _showSyncDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.sync, color: AppColors.primaryGreen),
            const SizedBox(width: 8),
            Text('Sync Data', style: AppTextStyles.tileTitle),
          ],
        ),
        content: Text(
          'Would you like to sync your data now?',
          style: AppTextStyles.bodyText,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTextStyles.buttonText.copyWith(
                color: AppColors.grey600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Syncing data...',
                    style: AppTextStyles.bodyText.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen),
            child: Text(
              'Sync Now',
              style: AppTextStyles.buttonText.copyWith(
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Navigation Helper
  void _navigateToPage(int index) {
    if (_pageController == null) return;
    setState(() => _currentIndex = index);
    _pageController!.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  /// Get Screen List Based on Role
  List<Widget> _getScreens(String role) {
    return role == 'surveyor'
        ? [
      const ClearTreeListWrapper(),
      const ClearMapWrapper(),
      const ClearAnalyticsScreen(),
    ]
        : [
      const ClearMapWrapper(),
    ];
  }

  /// Time-based Greeting
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  /// Time-based Greeting Icon
  IconData _getGreetingIcon() {
    final hour = DateTime.now().hour;
    if (hour < 12) return Icons.wb_sunny;
    if (hour < 17) return Icons.wb_sunny_outlined;
    return Icons.brightness_3;
  }

  @override
  void dispose() {
    _animationController?.dispose();
    _profileController?.dispose();
    _pageController?.dispose();
    super.dispose();
  }
}

class ClearAnalyticsScreen extends StatefulWidget {
  const ClearAnalyticsScreen({super.key});

  @override
  State<ClearAnalyticsScreen> createState() => _ClearAnalyticsScreenState();
}

class _ClearAnalyticsScreenState extends State<ClearAnalyticsScreen> with TickerProviderStateMixin {
  AnimationController? _chartController;
  Animation<double>? _chartAnimation;

  final AnalyticsService _analyticsService = AnalyticsService();

  // Data holders
  AnalyticsOverview? _overview;
  TotalTreesAnalytics? _totalTrees;
  List<HealthDistribution> _healthDistribution = [];
  MonthlyProgress? _monthlyProgress;
  List<ActivityTimeline> _activityTimeline = [];
  ProductivityMetrics? _productivity;
  List<SpeciesBreakdown> _speciesBreakdown = [];
  List<LocationHeatmap> _locationHeatmap = [];
  PersonalGoals? _personalGoals;
  List<RecentActivity> _recentActivities = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeChartController();
    _loadAllAnalytics();
  }

  void _initializeChartController() {
    try {
      _chartController = AnimationController(
        duration: const Duration(milliseconds: 1500),
        vsync: this,
      );
      if (_chartController != null) {
        _chartAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _chartController!, curve: Curves.easeInOut),
        );
        _chartController!.forward();
      }
    } catch (e) {
      print('Error initializing chart controller: $e');
    }
  }

  List<WeightedLatLng> _buildHeatPoints() {
    if (_locationHeatmap.isEmpty) return [];

    final maxTreeCount = _locationHeatmap
        .map((e) => e.treeCount)
        .reduce((a, b) => a > b ? a : b);

    return _locationHeatmap.map((location) {
      final weight = maxTreeCount == 0
          ? 0.0
          : (location.treeCount / maxTreeCount).clamp(0.0, 1.0);
      return WeightedLatLng(
        LatLng(location.latitude, location.longitude),
        weight,
      );
    }).toList();
  }



  Future<void> _loadAllAnalytics() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _analyticsService.getOverview(),
        _analyticsService.getTotalTrees(),
        _analyticsService.getHealthDistribution(),
        _analyticsService.getMonthlyProgress(targetThisMonth: 50),
        _analyticsService.getActivityTimeline(days: 30),
        _analyticsService.getProductivity(),
        _analyticsService.getSpeciesBreakdown(),
        _analyticsService.getLocationHeatmap(),
        _analyticsService.getPersonalGoals(monthlyTarget: 50),
        _analyticsService.getRecentActivity(limit: 10),
      ]);

      setState(() {
        _overview = results[0] as AnalyticsOverview?;
        _totalTrees = results[1] as TotalTreesAnalytics?;
        _healthDistribution = results[2] as List<HealthDistribution>;
        _monthlyProgress = results[3] as MonthlyProgress?;
        _activityTimeline = results[4] as List<ActivityTimeline>;
        _productivity = results[5] as ProductivityMetrics?;
        _speciesBreakdown = results[6] as List<SpeciesBreakdown>;
        _locationHeatmap = results[7] as List<LocationHeatmap>;
        _personalGoals = results[8] as PersonalGoals?;
        _recentActivities = results[9] as List<RecentActivity>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load analytics: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        color: AppColors.grey50,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primaryGreen),
              const SizedBox(height: 16),
              Text(
                'Loading Analytics...',
                style: AppTextStyles.bodyText.copyWith(color: AppColors.grey600),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Container(
        color: AppColors.grey50,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  _error!,
                  style: AppTextStyles.bodyText.copyWith(color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadAllAnalytics,
                icon: const Icon(Icons.refresh, color: AppColors.white),
                label: Text(
                  'Retry',
                  style: AppTextStyles.buttonText.copyWith(color: AppColors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      color: AppColors.grey50,
      child: RefreshIndicator(
        onRefresh: _loadAllAnalytics,
        color: AppColors.primaryGreen,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAnalyticsHeader(),
              const SizedBox(height: 20),
              _buildStatsGrid(),
              const SizedBox(height: 20),
              _buildHealthChart(),
              const SizedBox(height: 20),
              _buildMonthlyChart(),
              const SizedBox(height: 20),
              if (_speciesBreakdown.isNotEmpty) ...[
                _buildSpeciesBreakdown(),
                const SizedBox(height: 20),
              ],
              if (_productivity != null) ...[
                _buildProductivityCard(),
                const SizedBox(height: 20),
              ],
              if (_personalGoals != null) ...[
                _buildGoalsAndAchievements(),
                const SizedBox(height: 20),
              ],
              if (_activityTimeline.isNotEmpty) ...[
                _buildActivityTimelineChart(),
                const SizedBox(height: 20),
              ],
              if (_locationHeatmap.isNotEmpty) ...[
                _buildLocationHeatmap(),
                const SizedBox(height: 20),
              ],
              if (_recentActivities.isNotEmpty) ...[
                _buildRecentActivity(),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Analytics Header Section
  Widget _buildAnalyticsHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.analytics,
              color: AppColors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Analytics Dashboard',
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: AppColors.white,
                    fontSize: 20,
                  ),
                ),
                Text(
                  _overview != null
                      ? 'Total: ${_overview!.totalTrees} trees surveyed'
                      : 'Comprehensive data insights',
                  style: AppTextStyles.bodyText.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.success,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'LIVE',
              style: AppTextStyles.tileSubtitle.copyWith(
                color: AppColors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Statistics Grid with Real Data
  Widget _buildStatsGrid() {
    final stats = [
      StatCard(
        'Total Trees',
        '${_totalTrees?.totalTreesSurveyed ?? 0}',
        AppColors.primaryGreen,
        Icons.eco,
      ),
      StatCard(
        'This Week',
        '${_totalTrees?.treesThisWeek ?? 0}',
        AppColors.success,
        Icons.calendar_today,
      ),
      StatCard(
        'This Month',
        '${_totalTrees?.treesThisMonth ?? 0}',
        AppColors.warning,
        Icons.calendar_month,
      ),
      StatCard(
        'Daily Avg',
        '${_totalTrees?.dailyAverage.toStringAsFixed(1) ?? '0.0'}',
        AppColors.info,
        Icons.trending_up,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return AnimatedBuilder(
          animation: _chartAnimation ?? const AlwaysStoppedAnimation(1.0),
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, 20 * (1 - (_chartAnimation?.value ?? 1.0))),
              child: Opacity(
                opacity: _chartAnimation?.value ?? 1.0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: context.cardDecoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: stat.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(stat.icon, color: stat.color, size: 16),
                          ),
                          if (_totalTrees != null && _totalTrees!.growthRateWeekly > 0)
                            Icon(Icons.trending_up, color: stat.color, size: 16)
                          else if (_totalTrees != null && _totalTrees!.growthRateWeekly < 0)
                            Icon(Icons.trending_down, color: AppColors.error, size: 16),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        stat.value,
                        style: AppTextStyles.sectionTitle.copyWith(
                          color: stat.color,
                          fontSize: 20,
                        ),
                      ),
                      Text(
                        stat.title,
                        style: AppTextStyles.tileSubtitle.copyWith(
                          color: AppColors.grey600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Tree Health Chart with Real Data
  Widget _buildHealthChart() {
    final List<PieData> data = _healthDistribution.map((health) {
      Color color = AppColors.grey600;
      switch (health.healthStatus.toLowerCase()) {
        case 'healthy':
        case 'good':
          color = AppColors.success;
          break;
        case 'at risk':
        case 'moderate':
        case 'fair':
          color = AppColors.warning;
          break;
        case 'critical':
        case 'poor':
        case 'dead':
          color = AppColors.error;
          break;
      }
      return PieData(health.healthStatus, health.percentage, color);
    }).toList();

    if (data.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: context.cardDecoration,
        child: Column(
          children: [
            const Icon(Icons.health_and_safety, size: 48, color: AppColors.grey400),
            const SizedBox(height: 12),
            Text(
              'No health data available',
              style: AppTextStyles.bodyText.copyWith(color: AppColors.grey600),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.health_and_safety,
                  color: AppColors.success,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Tree Health Distribution',
                style: AppTextStyles.tileTitle.copyWith(fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: AnimatedBuilder(
              animation: _chartAnimation ?? const AlwaysStoppedAnimation(1.0),
              builder: (context, child) {
                return PieChart(
                  PieChartData(
                    sections: data.map((item) {
                      return PieChartSectionData(
                        value: item.value * (_chartAnimation?.value ?? 1.0),
                        title: '${(item.value * (_chartAnimation?.value ?? 1.0)).toInt()}%',
                        color: item.color,
                        radius: 60,
                        titleStyle: AppTextStyles.tileSubtitle.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    }).toList(),
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: data.map((item) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.label,
                    style: AppTextStyles.tileSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyChart() {
    if (_monthlyProgress == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: context.cardDecoration,
        child: Column(
          children: [
            const Icon(Icons.trending_up, size: 48, color: AppColors.grey400),
            const SizedBox(height: 12),
            Text(
              'No monthly data available',
              style: AppTextStyles.bodyText.copyWith(color: AppColors.grey600),
            ),
          ],
        ),
      );
    }

    final monthlyData = _monthlyProgress!.monthlyBreakdownCurrentYear;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.trending_up,
                  color: AppColors.primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Progress',
                      style: AppTextStyles.tileTitle.copyWith(fontSize: 16),
                    ),
                    Text(
                      '${_monthlyProgress!.treesThisMonth}/${_monthlyProgress!.targetThisMonth} trees '
                          '(${_monthlyProgress!.progressPercentage.toStringAsFixed(1)}%)',
                      style: AppTextStyles.tileSubtitle.copyWith(
                        fontSize: 12,
                        color: AppColors.grey600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _monthlyProgress!.progressPercentage / 100,
              minHeight: 12,
              backgroundColor: AppColors.grey300,
              valueColor: AlwaysStoppedAnimation<Color>(
                _monthlyProgress!.progressPercentage >= 100
                    ? AppColors.success
                    : AppColors.primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 20),

          if (monthlyData.isEmpty)
            Center(
              child: Text(
                'No monthly breakdown available',
                style: AppTextStyles.bodyText.copyWith(color: AppColors.grey600),
              ),
            )
          else
            SizedBox(
              height: 160,
              child: AnimatedBuilder(
                animation: _chartAnimation ?? const AlwaysStoppedAnimation(1.0),
                builder: (context, child) {
                  // Safely extract numeric values; handle String and null
                  final List<double> dataValues = monthlyData.map((monthMap) {
                    // Try to read a numeric field explicitly first
                    final dynamic value =
                        monthMap['value'] ??
                            monthMap['count'] ??
                            monthMap['trees'] ??
                            monthMap['total'] ??
                            monthMap.values.first;

                    if (value is num) {
                      return value.toDouble();
                    }
                    if (value is String) {
                      return double.tryParse(value) ?? 0.0;
                    }
                    return 0.0;
                  }).toList();

                  double maxValue =
                  dataValues.reduce((a, b) => a > b ? a : b);
                  if (maxValue <= 0) {
                    maxValue = 10; // fallback so chart is visible
                  }

                  return BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxValue * 1.2,
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              const months = [
                                'J',
                                'F',
                                'M',
                                'A',
                                'M',
                                'J',
                                'J',
                                'A',
                                'S',
                                'O',
                                'N',
                                'D',
                              ];
                              if (value.toInt() >= 0 &&
                                  value.toInt() < months.length) {
                                return Text(
                                  months[value.toInt()],
                                  style: AppTextStyles.tileSubtitle.copyWith(
                                    fontSize: 10,
                                    color: AppColors.grey600,
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(monthlyData.length, (i) {
                        final raw = dataValues[i];
                        final height =
                            raw * (_chartAnimation?.value ?? 1.0);

                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: height,
                              color: AppColors.primaryGreen,
                              width: 16,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }





  /// Species Breakdown
  Widget _buildSpeciesBreakdown() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.park,
                  color: AppColors.primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Species Breakdown',
                style: AppTextStyles.tileTitle.copyWith(fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._speciesBreakdown.take(5).map((species) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.grey50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.eco,
                      color: AppColors.primaryGreen,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          species.species,
                          style: AppTextStyles.tileTitle.copyWith(fontSize: 14),
                        ),
                        Text(
                          '${species.count} trees • Avg age: ${species.avgAge.toStringAsFixed(1)} yrs',
                          style: AppTextStyles.tileSubtitle.copyWith(
                            fontSize: 12,
                            color: AppColors.grey600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${species.percentage.toStringAsFixed(1)}%',
                    style: AppTextStyles.tileTitle.copyWith(
                      fontSize: 16,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  /// Productivity Card
  Widget _buildProductivityCard() {
    if (_productivity == null) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.speed,
                  color: AppColors.info,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Productivity Metrics',
                style: AppTextStyles.tileTitle.copyWith(fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildProductivityItem(
                  'Daily Rate',
                  '${_productivity!.surveysPerDay.toStringAsFixed(1)}',
                  Icons.today,
                ),
              ),
              Expanded(
                child: _buildProductivityItem(
                  'Current Streak',
                  '${_productivity!.streakCurrent} days',
                  Icons.local_fire_department,
                ),
              ),
              Expanded(
                child: _buildProductivityItem(
                  'Efficiency',
                  '${_productivity!.efficiencyScore.toStringAsFixed(0)}%',
                  Icons.speed,
                ),
              ),
            ],
          ),
          if (_productivity!.mostProductiveDay != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star, color: AppColors.success, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Most Productive: ${_productivity!.mostProductiveDay}',
                    style: AppTextStyles.tileSubtitle.copyWith(
                      fontSize: 12,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProductivityItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.info, size: 20),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.tileTitle.copyWith(
            fontSize: 16,
            color: AppColors.info,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.tileSubtitle.copyWith(
            fontSize: 10,
            color: AppColors.grey600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Goals and Achievements
  Widget _buildGoalsAndAchievements() {
    if (_personalGoals == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: AppColors.warning,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Goals & Achievements',
                style: AppTextStyles.tileTitle.copyWith(fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.warning.withOpacity(0.1),
                  AppColors.success.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Monthly Goal',
                      style: AppTextStyles.tileTitle.copyWith(fontSize: 14),
                    ),
                    Text(
                      '${_personalGoals!.monthlyProgress}/${_personalGoals!.monthlyTarget}',
                      style: AppTextStyles.tileTitle.copyWith(
                        fontSize: 18,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _personalGoals!.monthlyPercentage / 100,
                    minHeight: 8,
                    backgroundColor: AppColors.grey300,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.success,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_personalGoals!.badgesEarned.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Badges Earned',
              style: AppTextStyles.tileTitle.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _personalGoals!.badgesEarned.map((badge) {
                return Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.warning.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_events,
                        color: AppColors.warning,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        badge,
                        style: AppTextStyles.tileSubtitle.copyWith(
                          fontSize: 12,
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  /// Activity Timeline Chart
  Widget _buildActivityTimelineChart() {
    if (_activityTimeline.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.timeline,
                  color: AppColors.primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Activity Timeline (Last 30 Days)',
                style: AppTextStyles.tileTitle.copyWith(fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: AnimatedBuilder(
              animation: _chartAnimation ?? const AlwaysStoppedAnimation(1.0),
              builder: (context, child) {
                final spots = _activityTimeline
                    .asMap()
                    .entries
                    .map((e) =>
                    FlSpot(e.key.toDouble(), e.value.treesSurveyed.toDouble()))
                    .toList();
                return LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 5,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: AppColors.grey300,
                        strokeWidth: 1,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: true, reservedSize: 28)),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 5,
                          getTitlesWidget: (value, meta) {
                            int idx = value.toInt();
                            if (idx % 5 == 0 && idx >= 0 && idx < _activityTimeline.length) {
                              final date = DateTime.parse(_activityTimeline[idx].date);
                              return Text(
                                '${date.day}/${date.month}',
                                style: AppTextStyles.tileSubtitle.copyWith(
                                  fontSize: 10,
                                  color: AppColors.grey600,
                                ),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: AppColors.primaryGreen,
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.primaryGreen.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildLocationHeatmap() {
    if (_locationHeatmap.isEmpty) return const SizedBox.shrink();

    // Center of all points
    final centerLat = _locationHeatmap
        .map((e) => e.latitude)
        .reduce((a, b) => a + b) /
        _locationHeatmap.length;
    final centerLng = _locationHeatmap
        .map((e) => e.longitude)
        .reduce((a, b) => a + b) /
        _locationHeatmap.length;
    final center = LatLng(centerLat, centerLng);

    // Intensity scaling (log to reduce effect of extreme counts)
    final maxTreeCount = _locationHeatmap
        .map((e) => e.treeCount)
        .reduce((a, b) => a > b ? a : b);
    double _scaledIntensity(int count) {
      if (maxTreeCount <= 0) return 0.0;
      final v = count.toDouble().clamp(1.0, maxTreeCount.toDouble());
      final scaled = (log(v) / log(maxTreeCount.toDouble())).clamp(0.0, 1.0);
      return scaled.isNaN ? 0.0 : scaled;
    }

    // Marker heat “blobs”
    List<Marker> _buildHeatMarkers(double zoom) {
      // base radius grows slightly with zoom
      final baseRadius = 25.0 + (zoom - 4.0) * 4.0; // 4.5 -> ~27
      return _locationHeatmap.map((location) {
        final point = LatLng(location.latitude, location.longitude);
        final intensity = _scaledIntensity(location.treeCount);

        Color outer;
        Color mid;
        if (intensity < 0.33) {
          outer = Colors.green.withOpacity(0.35);
          mid = Colors.greenAccent.withOpacity(0.7);
        } else if (intensity < 0.66) {
          outer = Colors.orange.withOpacity(0.45);
          mid = Colors.deepOrangeAccent.withOpacity(0.8);
        } else {
          outer = Colors.red.withOpacity(0.55);
          mid = Colors.redAccent.withOpacity(0.9);
        }

        final radius = baseRadius + 35.0 * intensity;

        return Marker(
          point: point,
          width: radius * 2,
          height: radius * 2,
          child: GestureDetector(
            onTap: () => _showLocationDetails(location),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withOpacity(0.9), // bright core
                    mid,
                    outer,
                    outer.withOpacity(0.0),
                  ],
                  stops: const [0.0, 0.2, 0.6, 1.0],
                ),
              ),
            ),
          ),
        );
      }).toList();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header + legend button (unchanged)
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.map,
                  color: AppColors.primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Location Heatmap',
                      style: AppTextStyles.tileTitle.copyWith(fontSize: 16),
                    ),
                    Text(
                      '${_locationHeatmap.length} survey locations',
                      style: AppTextStyles.tileSubtitle.copyWith(
                        fontSize: 12,
                        color: AppColors.grey600,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _showHeatmapLegend,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.info_outline,
                          color: AppColors.info, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Legend',
                        style: AppTextStyles.tileSubtitle.copyWith(
                          fontSize: 11,
                          color: AppColors.info,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Map with zoom‑adaptive heat markers
          Container(
            height: 400,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.grey300, width: 1),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: StatefulBuilder(
                builder: (context, setStateSB) {
                  double currentZoom = 4.5;
                  return FlutterMap(
                    options: MapOptions(
                      initialCenter: center,
                      initialZoom: currentZoom,
                      minZoom: 2,
                      maxZoom: 18,
                      onPositionChanged: (pos, _) {
                        if (pos.zoom != null &&
                            pos.zoom != currentZoom) {
                          setStateSB(() => currentZoom = pos.zoom!);
                        }
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.geo_tagging',
                      ),
                      MarkerLayer(markers: _buildHeatMarkers(currentZoom)),
                    ],
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Legend row (same logic)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tree Density',
                  style: AppTextStyles.tileTitle.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildLegendItem('Low', Colors.green),
                    const SizedBox(width: 12),
                    _buildLegendItem('Medium', Colors.orange),
                    const SizedBox(width: 12),
                    _buildLegendItem('High', Colors.red),
                    const Spacer(),
                    Text(
                      'Tap areas for details',
                      style: AppTextStyles.tileSubtitle.copyWith(
                        fontSize: 11,
                        color: AppColors.grey600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Top locations list (unchanged)
          Text(
            'Top Survey Locations',
            style: AppTextStyles.tileTitle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 8),
          ..._locationHeatmap.take(5).map((location) {
            final intensity = _scaledIntensity(location.treeCount);
            Color indicatorColor;
            if (intensity < 0.33) {
              indicatorColor = Colors.green;
            } else if (intensity < 0.66) {
              indicatorColor = Colors.orange;
            } else {
              indicatorColor = Colors.red;
            }

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: indicatorColor,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      location.locationName,
                      style: AppTextStyles.tileSubtitle.copyWith(fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${location.treeCount} 🌳',
                    style: AppTextStyles.tileSubtitle.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: indicatorColor,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }





// Popup dialog showing marker details
  void _showLocationDetails(LocationHeatmap location) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.location_on, color: AppColors.primaryGreen),
            SizedBox(width: 8),
            Text('Location Details'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(location.locationName, style: AppTextStyles.sectionTitle),
            Text('${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}'),
            const SizedBox(height: 12),
            Text('🌳 ${location.treeCount} Trees'),
            const SizedBox(height: 8),
            Text('Health Distribution:', style: AppTextStyles.tileTitle),
            Text('🟢 Healthy: ${location.healthDistribution["healthy"] ?? 0}'),
            Text('🟠 Fair: ${location.healthDistribution["fair"] ?? 0}'),
            Text('🔴 Poor: ${location.healthDistribution["poor"] ?? 0}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

// Show legend dialog
  void _showHeatmapLegend() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.info_outline, color: AppColors.info),
            SizedBox(width: 8),
            Text('Heatmap Legend'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLegendExplanation('🟢 Low Density', AppColors.success, 'Areas with fewer trees (0-33%)'),
            _buildLegendExplanation('🟠 Medium Density', Colors.orange, 'Moderate tree counts (34-66%)'),
            _buildLegendExplanation('🔴 High Density', AppColors.error, 'High tree concentration (67-100%)'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Got it')),
        ],
      ),
    );
  }

// Build legend explanation row
  Widget _buildLegendExplanation(String title, Color color, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLegendItem(title, color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              description,
              style: AppTextStyles.bodyText.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

// Build small colored box legend indicator
  Widget _buildLegendItem(String label, Color color) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.black12, width: 1),
      ),
    );
  }

  Widget _buildRecentActivity() {
    if (_recentActivities.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.history,
                  color: AppColors.info,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Recent Activity',
                style: AppTextStyles.tileTitle.copyWith(fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: _recentActivities.map((activity) {
              final timeAgo = _timeAgoSinceDate(activity.createdAt);
              // Define description variable here properly
              final description = "${activity.species}, ${activity.health}, Age: ${activity.age}";
              return ListTile(
                title: Text(
                  description,
                  style: AppTextStyles.tileSubtitle.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  timeAgo,
                  style: AppTextStyles.tileSubtitle.copyWith(
                    color: AppColors.grey600,
                    fontSize: 12,
                  ),
                ),
                dense: true,
                contentPadding: EdgeInsets.zero,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }


  // Helper to format DateTime as relative time string
  String _timeAgoSinceDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 8) {
      return DateFormat('yMMMd').format(date);
    } else if (difference.inDays >= 1) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours >= 1) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes >= 1) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  @override
  void dispose() {
    _chartController?.dispose();
    super.dispose();
  }
}

// Data Classes for UI widgets
class StatCard {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  StatCard(this.title, this.value, this.color, this.icon);
}

class PieData {
  final String label;
  final double value;
  final Color color;

  PieData(this.label, this.value, this.color);
}


// Wrapper Widgets
class ClearTreeListWrapper extends StatelessWidget {
  const ClearTreeListWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.grey50,
      child: const TreeListScreen(),
    );
  }
}

class ClearMapWrapper extends StatelessWidget {
  const ClearMapWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.grey50,
      child: const MapAllTreesScreen(),
    );
  }
}
