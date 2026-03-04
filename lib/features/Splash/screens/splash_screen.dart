
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_tagging/core/services/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/screens/login_screen.dart';
import '../../home/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainAnimationController;
  late AnimationController _particleAnimationController;
  late AnimationController _logoAnimationController;
  late AnimationController _pageAnimationController;

  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoOpacityAnimation;
  late Animation<double> _titleSlideAnimation;
  late Animation<double> _subtitleFadeAnimation;
  late Animation<double> _cardSlideAnimation;
  late Animation<double> _particleFloatAnimation;
  late Animation<double> _statsCountAnimation;
  late Animation<double> _featureRevealAnimation;

  final PageController _pageViewController = PageController();
  int _currentPage = 0;
  bool _animationsStarted = false;
  bool _showStats = false;
  bool _hasSeenOnboarding = false;
  bool _checkedOnboarding = false;

  final List<Color> _backgroundColors = [
    const Color(0xFFF8FDFF),
    const Color(0xFFF5FAF8),
    const Color(0xFFF7FBF9),
  ];
  final List<Color> _primaryColors = [
    const Color(0xFF4CAF50),
    const Color(0xFF66BB6A),
    const Color(0xFF81C784),
  ];
  final List<Color> _accentColors = [
    const Color(0xFF2E7D32),
    const Color(0xFF388E3C),
    const Color(0xFF43A047),
  ];

  final List<Map<String, dynamic>> _appStats = [
    {'label': 'Trees Tracked', 'value': '50K+', 'icon': Icons.eco},
    {'label': 'CO₂ Saved', 'value': '125T', 'icon': Icons.cloud},
    {'label': 'Cities', 'value': '25+', 'icon': Icons.location_city},
  ];

  final List<Map<String, dynamic>> _features = [
    {
      'icon': Icons.camera_alt_outlined,
      'title': 'Smart Tree Capture',
      'subtitle': 'AI-Powered Species Recognition',
      'description': 'Advanced computer vision technology that automatically identifies tree species, estimates age, and assesses health conditions using machine learning algorithms trained on thousands of tree images.',
      'keyFeatures': [
        'Automatic Species Detection',
        'Health Assessment AI',
        'Age Estimation Algorithm',
        'Disease Pattern Recognition'
      ],
      'techSpecs': [
        '99.2% Accuracy Rate',
        'Works in 15+ Languages',
        'Supports 500+ Species',
        'Offline Processing'
      ],
      'color': const Color(0xFF4CAF50),
      'benefits': ['AI Recognition', 'GPS Precision', 'Offline Capture']
    },
    {
      'icon': Icons.cloud_sync_outlined,
      'title': 'Seamless Data Sync',
      'subtitle': 'Enterprise-Grade Synchronization',
      'description': 'Intelligent synchronization system that works even in remote locations with poor connectivity. Data is encrypted and stored locally, then synchronized when network is available.',
      'keyFeatures': [
        'Offline Data Storage',
        'Auto-Sync Technology',
        'Data Encryption',
        'Conflict Resolution'
      ],
      'techSpecs': [
        'End-to-End Encryption',
        '10MB/sec Sync Speed',
        '99.9% Uptime SLA',
        'Real-time Backup'
      ],
      'color': const Color(0xFF2196F3),
      'benefits': ['Offline Support', 'Smart Sync', 'Data Integrity']
    },
    {
      'icon': Icons.analytics_outlined,
      'title': 'Advanced Analytics',
      'subtitle': 'Environmental Impact Intelligence',
      'description': 'Comprehensive analytics dashboard with carbon footprint tracking, health monitoring, growth predictions, and environmental impact assessment with detailed reporting.',
      'keyFeatures': [
        'Carbon Footprint Tracking',
        'Health Pattern Analysis',
        'Growth Predictions',
        'Environmental Impact Reports'
      ],
      'techSpecs': [
        'Real-time Dashboard',
        'Predictive Analytics',
        'Custom Report Builder',
        'Export to Multiple Formats'
      ],
      'color': const Color(0xFFFF9800),
      'benefits': ['Carbon Tracking', 'Health Analysis', 'Predictions']
    },
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.height < 700;
    final isTablet = size.width > 600;

    // Show loading spinner while checking onboarding state
    if (!_checkedOnboarding) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _backgroundColors,
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              if (_animationsStarted) _buildEnhancedParticles(),
              SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: size.height -
                        MediaQuery.of(context).padding.top -
                        MediaQuery.of(context).padding.bottom,
                  ),
                  child: Column(
                    children: [
                      _buildOptimizedHeader(isSmallScreen, isTablet),
                      Container(
                        height: isSmallScreen ? 420 : (isTablet ? 500 : 460),
                        child: _buildEnhancedPageView(isSmallScreen, isTablet),
                      ),
                      _buildOptimizedBottomSection(isSmallScreen, isTablet),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  @override
  void initState() {
    super.initState();
    _checkOnboardingAndAuth();
  }

  Future<void> _checkOnboardingAndAuth() async {
    final prefs = await SharedPreferences.getInstance();
    _hasSeenOnboarding = prefs.getBool('onboarding_seen') ?? false;
    final refreshToken = prefs.getString('refresh_token');

    final auth = Provider.of<AuthProvider>(context, listen: false);
    await auth.loadFromStorage();

    if (_hasSeenOnboarding) {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        final success = await auth.refreshUserToken();
        if (success) {
          _navigateToHome();
          return;
        }
      }
      _navigateToLogin();
    } else {
      _startAnimationSequence();
      setState(() {
        _checkedOnboarding = true;
      });
    }
  }

  void _startAnimationSequence() {
    _initializeAnimations();
    _logoAnimationController.forward();
    _mainAnimationController.forward();
    _particleAnimationController.repeat();
    _pageAnimationController.forward();

    setState(() {
      _animationsStarted = true;
      _showStats = true;
      _checkedOnboarding = true;
    });
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final refreshToken = prefs.getString('refresh_token');
    if (refreshToken != null && refreshToken.isNotEmpty) {
      final success = await auth.refreshUserToken();
      if (success) {
        _navigateToHome();
        return;
      }
    }
    _navigateToLogin();
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ClearModernHomeScreen()),
    );
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _initializeAnimations() {
    _mainAnimationController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    _particleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 8000),
      vsync: this,
    );
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pageAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoAnimationController,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );
    _logoOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoAnimationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );
    _titleSlideAnimation = Tween<double>(begin: 60.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainAnimationController,
        curve: const Interval(0.2, 0.6, curve: Curves.easeOutCubic),
      ),
    );
    _subtitleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainAnimationController,
        curve: const Interval(0.4, 0.7, curve: Curves.easeOut),
      ),
    );
    _cardSlideAnimation = Tween<double>(begin: 100.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainAnimationController,
        curve: const Interval(0.5, 0.9, curve: Curves.easeOutCubic),
      ),
    );
    _statsCountAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainAnimationController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
      ),
    );
    _featureRevealAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _particleFloatAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _particleAnimationController, curve: Curves.linear),
    );
  }

  void _goToNext() {
    HapticFeedback.lightImpact();
    _completeOnboarding();
  }

  void _nextPage() {
    HapticFeedback.selectionClick();
    final nextPage = _currentPage + 1;
    if (nextPage < _features.length) {
      _pageViewController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
      _pageAnimationController.reset();
      _pageAnimationController.forward();
    }
  }

  Widget _buildOptimizedHeader(bool isSmallScreen, bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 48 : 24,
        vertical: isSmallScreen ? 8 : 16,
      ),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _logoAnimationController,
            builder: (context, child) {
              return Transform.scale(
                scale: _logoScaleAnimation.value,
                child: Opacity(
                  opacity: _logoOpacityAnimation.value,
                  child: Container(
                    width: isSmallScreen ? 70 : (isTablet ? 100 : 85),
                    height: isSmallScreen ? 70 : (isTablet ? 100 : 85),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_primaryColors[0], _primaryColors[1]],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryColors[0].withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.eco,
                          color: Colors.white,
                          size: isSmallScreen ? 35 : (isTablet ? 50 : 42),
                        ),
                        Positioned(
                          bottom: 6,
                          right: 6,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.check,
                              color: _primaryColors[0],
                              size: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: isSmallScreen ? 12 : 20),
          AnimatedBuilder(
            animation: _titleSlideAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _titleSlideAnimation.value),
                child: Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [_accentColors[0], _accentColors[1]],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: Text(
                        "GreenTrace",
                        style: GoogleFonts.inter(
                          fontSize: isSmallScreen ? 28 : (isTablet ? 42 : 36),
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ),
                    SizedBox(height: 4),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: _primaryColors[0].withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _primaryColors[0].withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        "AI-Powered Forest Intelligence",
                        style: GoogleFonts.inter(
                          fontSize: isSmallScreen ? 11 : (isTablet ? 14 : 12),
                          fontWeight: FontWeight.w600,
                          color: _accentColors[0],
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (_showStats) ...[
            SizedBox(height: isSmallScreen ? 16 : 24),
            AnimatedBuilder(
              animation: _statsCountAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _statsCountAnimation.value,
                  child: _buildOptimizedStatsSection(isSmallScreen, isTablet),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOptimizedStatsSection(bool isSmallScreen, bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: _appStats.map((stat) {
          return Expanded(
            child: Column(
              children: [
                Icon(
                  stat['icon'] as IconData,
                  color: _primaryColors[0],
                  size: isSmallScreen ? 20 : 24,
                ),
                SizedBox(height: 6),
                Text(
                  stat['value'] as String,
                  style: GoogleFonts.inter(
                    fontSize: isSmallScreen ? 16 : 18,
                    fontWeight: FontWeight.w800,
                    color: _accentColors[0],
                  ),
                ),
                Text(
                  stat['label'] as String,
                  style: GoogleFonts.inter(
                    fontSize: isSmallScreen ? 9 : 11,
                    fontWeight: FontWeight.w500,
                    color: _accentColors[1],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEnhancedPageView(bool isSmallScreen, bool isTablet) {
    return AnimatedBuilder(
      animation: _cardSlideAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _cardSlideAnimation.value),
          child: PageView.builder(
            controller: _pageViewController,
            onPageChanged: (page) {
              if (mounted) {
                setState(() {
                  _currentPage = page;
                });
                _pageAnimationController.reset();
                _pageAnimationController.forward();
              }
            },
            itemCount: _features.length,
            itemBuilder: (context, index) {
              final feature = _features[index];
              return AnimatedBuilder(
                animation: _featureRevealAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 0.85 + (_featureRevealAnimation.value * 0.15),
                    child: Opacity(
                      opacity: _featureRevealAnimation.value,
                      child: _buildEnhancedFeaturePage(feature, isSmallScreen, isTablet),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEnhancedFeaturePage(Map<String, dynamic> feature, bool isSmallScreen, bool isTablet) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: isTablet ? 48 : (isSmallScreen ? 16 : 24),
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isSmallScreen ? 18 : (isTablet ? 28 : 22)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: isSmallScreen ? 80 : (isTablet ? 100 : 90),
              height: isSmallScreen ? 80 : (isTablet ? 100 : 90),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    (feature['color'] as Color).withOpacity(0.1),
                    (feature['color'] as Color).withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: (feature['color'] as Color).withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Icon(
                feature['icon'] as IconData,
                color: feature['color'] as Color,
                size: isSmallScreen ? 40 : (isTablet ? 50 : 45),
              ),
            ),
            SizedBox(height: isSmallScreen ? 12 : 16),
            Text(
              feature['title'] as String,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: isSmallScreen ? 20 : (isTablet ? 26 : 22),
                fontWeight: FontWeight.w800,
                color: _accentColors[0],
                letterSpacing: -0.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: isSmallScreen ? 4 : 6),
            Text(
              feature['subtitle'] as String,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: isSmallScreen ? 12 : (isTablet ? 16 : 14),
                fontWeight: FontWeight.w600,
                color: feature['color'] as Color,
              ),
            ),
            SizedBox(height: isSmallScreen ? 8 : 12),
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              decoration: BoxDecoration(
                color: (feature['color'] as Color).withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                feature['description'] as String,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: isSmallScreen ? 11 : 13,
                  fontWeight: FontWeight.w400,
                  color: _accentColors[2],
                  height: 1.3,
                ),
                maxLines: isSmallScreen ? 3 : 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: isSmallScreen ? 10 : 14),
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
              decoration: BoxDecoration(
                color: (feature['color'] as Color).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (feature['color'] as Color).withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: feature['color'] as Color,
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Key Features',
                        style: GoogleFonts.inter(
                          fontSize: isSmallScreen ? 12 : 13,
                          fontWeight: FontWeight.w700,
                          color: feature['color'] as Color,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: isSmallScreen ? 3.5 : 4,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 4,
                    children:
                    (feature['keyFeatures'] as List<String>).map((keyFeature) {
                      return Container(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              color: feature['color'] as Color,
                              size: 12,
                            ),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                keyFeature,
                                style: GoogleFonts.inter(
                                  fontSize: isSmallScreen ? 9 : 10,
                                  fontWeight: FontWeight.w600,
                                  color: _accentColors[0],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            SizedBox(height: isSmallScreen ? 8 : 10),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(isSmallScreen ? 8 : 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          (feature['color'] as Color).withOpacity(0.1),
                          (feature['color'] as Color).withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.speed,
                          color: feature['color'] as Color,
                          size: 16,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Performance',
                          style: GoogleFonts.inter(
                            fontSize: isSmallScreen ? 10 : 11,
                            fontWeight: FontWeight.w700,
                            color: feature['color'] as Color,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          (feature['techSpecs'] as List<String>)[0],
                          style: GoogleFonts.inter(
                            fontSize: isSmallScreen ? 8 : 9,
                            fontWeight: FontWeight.w500,
                            color: _accentColors[1],
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(isSmallScreen ? 8 : 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          (feature['color'] as Color).withOpacity(0.1),
                          (feature['color'] as Color).withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.security,
                          color: feature['color'] as Color,
                          size: 16,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Security',
                          style: GoogleFonts.inter(
                            fontSize: isSmallScreen ? 10 : 11,
                            fontWeight: FontWeight.w700,
                            color: feature['color'] as Color,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          (feature['techSpecs'] as List<String>)[2],
                          style: GoogleFonts.inter(
                            fontSize: isSmallScreen ? 8 : 9,
                            fontWeight: FontWeight.w500,
                            color: _accentColors[1],
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isSmallScreen ? 10 : 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: (feature['benefits'] as List<String>).map((benefit) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: (feature['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: (feature['color'] as Color).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: feature['color'] as Color,
                        size: 12,
                      ),
                      SizedBox(width: 5),
                      Text(
                        benefit,
                        style: GoogleFonts.inter(
                          fontSize: isSmallScreen ? 10 : 11,
                          fontWeight: FontWeight.w600,
                          color: feature['color'] as Color,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptimizedBottomSection(bool isSmallScreen, bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 48 : 24,
        vertical: isSmallScreen ? 12 : 20,
      ),
      child: Column(
        children: [
          _buildEnhancedPageIndicator(),
          SizedBox(height: isSmallScreen ? 16 : 24),
          Row(
            children: [
              if (_currentPage < _features.length - 1) ...[
                Expanded(
                  child: _buildSecondaryButton("Skip", _completeOnboarding, isSmallScreen),
                ),
                SizedBox(width: 16),
              ],
              Expanded(
                flex: _currentPage < _features.length - 1 ? 2 : 1,
                child: _buildPrimaryButton(
                  _currentPage == _features.length - 1 ? "Get Started" : "Continue",
                  _currentPage == _features.length - 1 ? _completeOnboarding : _nextPage,
                  isSmallScreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_features.length, (index) {
        final isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 6,
          width: isActive ? 24 : 6,
          decoration: BoxDecoration(
            gradient: isActive
                ? LinearGradient(colors: [_primaryColors[0], _primaryColors[1]])
                : null,
            color: isActive ? null : _primaryColors[0].withOpacity(0.3),
            borderRadius: BorderRadius.circular(3),
            boxShadow: isActive
                ? [
              BoxShadow(
                color: _primaryColors[0].withOpacity(0.4),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ]
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildPrimaryButton(String text, VoidCallback onPressed, bool isSmallScreen) {
    return Container(
      height: isSmallScreen ? 48 : 52,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryColors[0], _primaryColors[1]],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: _primaryColors[0].withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  text,
                  style: GoogleFonts.inter(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  text == "Get Started" ? Icons.rocket_launch : Icons.arrow_forward,
                  color: Colors.white,
                  size: isSmallScreen ? 18 : 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton(String text, VoidCallback onPressed, bool isSmallScreen) {
    return Container(
      height: isSmallScreen ? 48 : 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _primaryColors[0].withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            alignment: Alignment.center,
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: isSmallScreen ? 14 : 16,
                fontWeight: FontWeight.w600,
                color: _accentColors[0],
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedParticles() {
    return AnimatedBuilder(
      animation: _particleFloatAnimation,
      builder: (context, child) {
        return Stack(
          children: List.generate(8, (index) {
            final progress = (_particleFloatAnimation.value + index / 8) % 1.0;
            final angle = progress * 2 * math.pi;
            final radius = 40 + (index % 3) * 20;
            final x = MediaQuery.of(context).size.width / 2 +
                math.cos(angle + index * math.pi / 4) * radius;
            final y = MediaQuery.of(context).size.height * 0.25 +
                math.sin(angle * 0.6 + index * math.pi / 3) * 25;

            return Positioned(
              left: x - 2,
              top: y - 2,
              child: Container(
                width: 3 + (index % 3).toDouble(),
                height: 3 + (index % 3).toDouble(),
                decoration: BoxDecoration(
                  color: _primaryColors[index % 3].withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

