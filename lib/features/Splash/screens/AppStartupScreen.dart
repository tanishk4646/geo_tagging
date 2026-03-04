import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:your_app/core/services/auth_provider.dart';
import 'package:your_app/core/services/onboarding_service.dart';
import 'package:your_app/features/auth/screens/login_screen.dart';
import 'package:your_app/features/home/screens/home_screen.dart';
import 'package:your_app/features/onboarding/screens/onboarding_screen.dart';

import '../../../core/services/auth_provider.dart';
import '../../../core/services/onboardingservice.dart';
import '../../auth/screens/login_screen.dart';
import '../../home/screens/home_screen.dart';

class AppStartupScreen extends StatefulWidget {
  const AppStartupScreen({Key? key}) : super(key: key);

  @override
  State<AppStartupScreen> createState() => _AppStartupScreenState();
}

class _AppStartupScreenState extends State<AppStartupScreen> {
  bool _loading = true;
  bool _seenOnboarding = false;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkInitialStatus();
  }

  Future<void> _checkInitialStatus() async {
    final onboardingSeen = await OnboardingService.hasSeenOnboarding();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.loadFromStorage();
    final loggedIn = authProvider.isLoggedIn;

    setState(() {
      _seenOnboarding = onboardingSeen;
      _loggedIn = loggedIn;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      // Show splash/loading screen or indicator
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_seenOnboarding) {
      return OnboardingScreen(
        onFinish: () async {
          await OnboardingService.setOnboardingSeen();
          setState(() {
            _seenOnboarding = true;
          });
        },
      );
    }

    if (_loggedIn) {
      return const ClearModernHomeScreen();
    }

    return const LoginScreen();
  }
}
