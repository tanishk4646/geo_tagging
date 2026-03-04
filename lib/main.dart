
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_tagging/features/Splash/screens/splash_screen.dart';
import 'package:geo_tagging/core/services/auth_provider.dart';
import 'package:geo_tagging/core/services/tree_provider.dart';
import 'package:geo_tagging/core/services/sync_service.dart';
import 'package:geo_tagging/core/services/notification_provider.dart';
import 'package:geo_tagging/features/auth/screens/login_screen.dart';
import 'package:geo_tagging/features/home/screens/home_screen.dart';
import 'package:geo_tagging/core/theme/app_theme.dart';
import 'package:geo_tagging/features/profile/screens/deactivate_all_device.dart';
import 'package:provider/provider.dart';
import 'package:geo_tagging/data/local/db_helper.dart';
import 'package:flutter/foundation.dart'; // ✅ Add this for kDebugMode


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set status bar style for splash
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));


  await SyncService.instance.loadSettings();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TreeProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider.value(value: SyncService.instance),
      ],
      child: MaterialApp(
        title: 'Geo Tree Mapping',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,

        // Start app with splash or routing logic for onboarding/auth
        home: const SplashScreen(),

        // Optional named routes
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const ClearModernHomeScreen(),
          '/deactivate-account': (context) => const DeactivateAccountScreen(),
        },
      ),
    );
  }
}
