
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:geo_tagging/features/profile/screens/about.dart';
import 'package:geo_tagging/features/profile/screens/help_screen.dart';
import 'package:geo_tagging/features/profile/screens/privacy_policy.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/auth_provider.dart';
import '../../../core/services/tree_provider.dart';
import '../../../core/services/sync_service.dart';
import '../../../core/services/notification_provider.dart';
import '../../../core/services/profile_service.dart';
import '../../notifications/screens/notification_screen.dart';
import 'settings_screen.dart';

class EnhancedProfileScreen extends StatefulWidget {
  const EnhancedProfileScreen({super.key});

  @override
  State<EnhancedProfileScreen> createState() => _EnhancedProfileScreenState();
}

class _EnhancedProfileScreenState extends State<EnhancedProfileScreen>
    with SingleTickerProviderStateMixin {
  File? _profileImage;
  Map<String, dynamic>? _profileData;
  bool _isLoading = true;
  bool _isSyncing = false;
// ** CHANGE 1: Added flag to track image upload status **
  bool _isUploadingImage = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    );
    // // ** Change: Call fetchCurrentProfile on startup to auto load profile data **
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _loadProfile();
    // Load profile on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // // Load profile from AuthProvider refreshed from backend
  // Future<void> _loadProfile() async {
  //   setState(() => _isLoading = true);
  //   try {
  //     final auth = context.read<AuthProvider>();

  //file upload

  Future<String> uploadFileToStorage(File file) async {
    // TODO: Replace this stub with actual file upload logic.
    // For example, upload to Firebase Storage, Cloudinary, or your backend storage system.
    // Return a public URL string of the uploaded image.
    await Future.delayed(const Duration(seconds: 2)); // simulate upload delay
    return "https://your.cdn.com/path/to/uploaded_image.jpg"; // replace with actual URL after upload
  }

// ** CHANGE 2: Improved profile loading with better error handling **
  Future<void> _loadProfile() async {
    if (!mounted) return;

    setState(() => _isLoading = true);
    try {
      final auth = context.read<AuthProvider>();

      final success = await auth.fetchCurrentProfile();

      if (!mounted) return;

      if (success) {
        setState(() {
          final user = auth.user;
          if (user != null) {
            _profileData = {
              'id': user.id ?? 'N/A',
              'email': user.email,
              'role': user.role ?? 'Surveyor',
              'phone_number': user.phoneNumber ?? 'N/A',
              'created_at': user.createdAt?.toIso8601String() ?? 'N/A',
              'name': user.name ?? '',
              // add other fields as needed
              // ** CHANGE 4: Added profile image URL from backend **
              'profile_image_url': user.profilePhoto ?? '',
            };
          }
          _isLoading = false;
        });
        _animationController.forward();
      } else {
        // ** CHANGE 5: Handle failed profile fetch **
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to load profile data'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load profile: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: const EdgeInsets.all(24),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Choose Profile Photo',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildImageSourceCard(
                        Icons.camera_alt_rounded,
                        'Camera',
                        const Color(0xFF2E7D32),
                        () => Navigator.pop(context, ImageSource.camera)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildImageSourceCard(
                        Icons.photo_library_rounded,
                        'Gallery',
                        const Color(0xFF1976D2),
                        () => Navigator.pop(context, ImageSource.gallery)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (source != null) {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (picked != null) {
  final file = File(picked.path);

  setState(() {
    _profileImage = file;
    _isUploadingImage = true;
  });

  try {
    final auth = context.read<AuthProvider>();

    // Convert file to Base64
    final bytes = await file.readAsBytes();
    final base64Str = base64Encode(bytes);

    // Call backend API to update profile photo with BASE64
    final success = await auth.uploadProfilePhoto(base64Str);

    if (success && mounted) {
      setState(() {
        // Store Base64 in local state so UI updates immediately
        _profileData?['profile_image_url'] = base64Str;
        _isUploadingImage = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Profile image updated successfully'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
      return;
    }

    if (mounted) {
      setState(() => _isUploadingImage = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Failed to upload profile image'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } catch (e) {
    if (mounted) {
      setState(() => _isUploadingImage = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error uploading image: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

    }
  }

  Widget _buildImageSourceCard(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withOpacity(0.7)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 40),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

// ** CHANGE 8: Added method to get display name with priority to 'name' field **
  String _getDisplayName(AuthProvider auth) {
    // First try to use the actual name field
    final name = _profileData?['name'];
    if (name != null && name.toString().trim().isNotEmpty) {
      return name;
    }

    // Fallback to email-based display name
    final email = _profileData?['email'] ?? auth.user?.email ?? 'User';
    if (email == 'User') return email;

    return email
        .split('@')
        .first
        .replaceAll('.', ' ')
        .split(' ')
        .map((word) =>
            word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAF8),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2E7D32).withOpacity(0.2),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFF2E7D32)),
                    strokeWidth: 3,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Loading your profile...',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF1B5E20),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

final auth = context.watch<AuthProvider>();
final syncSvc = context.read<SyncService?>();
final notificationProvider = context.read<NotificationProvider>();

// Use phone number instead of user ID as requested
String phoneNumber =
    _profileData?['phone_number'] ?? auth.user?.phoneNumber ?? 'N/A';
String email = _profileData?['email'] ?? auth.user?.email ?? 'No email';
String role = _profileData?['role'] ?? auth.user?.role ?? 'Surveyor';
String createdAt = _profileData?['created_at'] ?? 'N/A';

// This now stores BASE64 from backend/local
String? profileImageBase64 =
    _profileData?['profile_image_url'] as String? ?? auth.user?.profilePhoto;

// Decode Base64 once, re‑use in CircleAvatar
Uint8List? profileImageBytes;
if (profileImageBase64 != null && profileImageBase64.isNotEmpty) {
  try {
    profileImageBytes = base64Decode(profileImageBase64);
  } catch (_) {
    profileImageBytes = null;
  }
}

String memberSince = 'Recently';
if (createdAt != 'N/A') {
  try {
    final date = DateTime.parse(createdAt);
    memberSince = '${date.day}/${date.month}/${date.year}';
  } catch (e) {
    memberSince = createdAt;
  }
}


    String displayName = _getDisplayName(auth);
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      body: RefreshIndicator(
        onRefresh: _loadProfile,
        color: const Color(0xFF2E7D32),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 280,
              floating: false,
              pinned: true,
              elevation: 0,
              backgroundColor: const Color(0xFF2E7D32),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF1B5E20),
                            Color(0xFF2E7D32),
                            Color(0xFF388E3C),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      right: -60,
                      top: -60,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.05),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -40,
                      bottom: 40,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.03),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 30,
                      top: 100,
                      child: Icon(
                        Icons.eco_rounded,
                        size: 60,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 0,
                      right: 0,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _pickImage,
                              child: Hero(
                                tag: 'profile_avatar',
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 20,
                                        spreadRadius: 5,
                                      ),
                                    ],
                                  ),
                                  child: Stack(
  children: [
    CircleAvatar(
      radius: 65,
      backgroundColor: Colors.white,
      child: CircleAvatar(
        radius: 60,
        backgroundColor: const Color(0xFFE8F5E9),
        // 1) Prefer local file if user just picked one
        // 2) Else use Base64 from backend
        backgroundImage: _profileImage != null
    ? FileImage(_profileImage!)
    : (profileImageBytes != null ? MemoryImage(profileImageBytes) : null),
child: (_profileImage == null && profileImageBytes == null)
    ? Icon(
        Icons.person_rounded,
        size: 60,
        color: Colors.green.shade700,
      )
    : null,

      ),
    ),
    if (_isUploadingImage)
      Positioned.fill(
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withOpacity(0.5),
          ),
          child: const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ),
      ),
    Positioned(
      bottom: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF43A047),
              Color(0xFF66BB6A),
            ],
          ),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 3,
          ),
        ),
        child: const Icon(
          Icons.camera_alt_rounded,
          size: 18,
          color: Colors.white,
        ),
      ),
    ),
  ],
),

                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              displayName,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.4),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_user_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    role.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings_rounded, color: Colors.white),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
                Consumer<NotificationProvider>(
                  builder: (context, notifications, _) {
                    return IconButton(
                      icon: const Icon(
                        Icons.notifications_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationScreen(),
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileInfoCard(phoneNumber, email,
                        memberSince), // changed userId to phoneNumber
                    const SizedBox(height: 20),
                    _buildQuickActionsCard(syncSvc, auth),
                    const SizedBox(height: 20),
                    _buildAccountSettingsCard(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfoCard(
      String phoneNumber, String email, String memberSince) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Profile Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B5E20),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade200),
          _buildInfoRow(
            Icons.email_rounded,
            'Email Address',
            email,
            const Color(0xFF1976D2),
          ),
          Divider(height: 1, indent: 68, color: Colors.grey.shade100),
          _buildInfoRow(
            Icons.phone_rounded, // changed icon to phone
            'Mobile Number', // changed label from User ID to Mobile Number
            phoneNumber.length > 20
                ? '${phoneNumber.substring(0, 20)}...'
                : phoneNumber,
            const Color(0xFF7B1FA2),
          ),
          Divider(height: 1, indent: 68, color: Colors.grey.shade100),
          _buildInfoRow(
            Icons.calendar_today_rounded,
            'Member Since',
            memberSince,
            const Color(0xFFFF9800),
          ),
        ],
      ),
    );
  }


  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7B1FA2), Color(0xFFBA68C8)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Account Settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B5E20),
                  ),
                ),
              ],
            ),
          ),
          // Add any further settings options here if needed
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

  Widget _buildSettingsTile(
      IconData icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF2E7D32),
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsCard(SyncService? syncSvc, AuthProvider auth) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.flash_on_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B5E20),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade200),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        icon: _isSyncing
                            ? Icons.sync_rounded
                            : Icons.cloud_sync_rounded,
                        label: _isSyncing ? 'Syncing...' : 'Sync Data',
                        gradient: const [Color(0xFF1976D2), Color(0xFF42A5F5)],
                        onPressed:
                            _isSyncing ? null : () => _handleSync(syncSvc),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildActionButton(
                        icon: Icons.refresh_rounded,
                        label: 'Refresh',
                        gradient: const [Color(0xFF2E7D32), Color(0xFF66BB6A)],
                        onPressed: _loadProfile,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: _buildActionButton(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    gradient: const [Color(0xFFD32F2F), Color(0xFFEF5350)],
                    onPressed: () => _confirmLogout(auth),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: _buildActionButton(
                    icon: Icons.logout_rounded,
                    label: 'Logout from All Devices',
                    gradient: const [Color(0xFFB71C1C), Color(0xFFD32F2F)],
                    onPressed: () => _confirmLogoutAllDevices(auth),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required List<Color> gradient,
    required VoidCallback? onPressed,
  }) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
          gradient: onPressed != null
              ? LinearGradient(colors: gradient)
              : LinearGradient(
                  colors: [Colors.grey.shade300, Colors.grey.shade400],
                ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: onPressed != null
              ? [
                  BoxShadow(
                    color: gradient[0].withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Center(
              child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          )),
        ),
      ),
    );
  }

  Future<void> _handleSync(SyncService? syncSvc) async {
    setState(() => _isSyncing = true);
    try {
      await syncSvc?.syncPending();
      if (mounted) {
        context.read<NotificationProvider>().addNotification(
              "✅ All data synced successfully",
            );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Sync completed successfully'),
            backgroundColor: Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Sync failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }
}
