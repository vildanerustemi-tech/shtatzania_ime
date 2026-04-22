import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shtatzania_ime_new/services/notification_service.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/screens/splash_screen.dart';
import 'package:shtatzania_ime_new/screens/onboarding_screen.dart';
import 'package:shtatzania_ime_new/screens/auth/login_screen.dart';
import 'package:shtatzania_ime_new/screens/auth/signup_screen.dart';
import 'package:shtatzania_ime_new/screens/auth/forgot_password_screen.dart';
import 'package:shtatzania_ime_new/screens/main_navigation_screen.dart';
import 'package:shtatzania_ime_new/screens/calendar/calendar_screen.dart';
import 'package:shtatzania_ime_new/screens/favorites/favorites_screen.dart';
import 'package:shtatzania_ime_new/screens/reminders/reminders_screen.dart';
import 'package:shtatzania_ime_new/screens/calculator/calculator_screen.dart';
import 'package:shtatzania_ime_new/screens/calculator/ovulation_calculator_screen.dart';
import 'package:shtatzania_ime_new/screens/tracking/photo_gallery_screen.dart';
import 'package:shtatzania_ime_new/screens/tracking/weight_tracking_screen.dart';
import 'package:shtatzania_ime_new/screens/tracking/glucose_tracking_screen.dart';
import 'package:shtatzania_ime_new/screens/tracking/bp_tracking_screen.dart';
import 'package:shtatzania_ime_new/screens/tracking/kick_counter_screen.dart';
import 'package:shtatzania_ime_new/screens/settings/settings_screen.dart';
import 'package:shtatzania_ime_new/screens/settings/privacy_policy_screen.dart';
import 'package:shtatzania_ime_new/screens/settings/about_screen.dart';
import 'package:shtatzania_ime_new/services/auth_wrapper.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shtatzania_ime_new/services/analytics_service.dart';

final analyticsService = AnalyticsService();

void main() async {
  // MUST be the first line - Ensures Flutter bindings are ready
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase using native configuration (GoogleService-Info.plist for iOS and google-services.json for Android)
  await Firebase.initializeApp();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }
  // Initialize other services
  await NotificationService().init();
  await AdService().init();
  
  // Track app open
  analyticsService.logAppOpen();
  
  runApp(const PregnancyApp());
}

class PregnancyApp extends StatefulWidget {
  const PregnancyApp({super.key});

  @override
  State<PregnancyApp> createState() => _PregnancyAppState();
}

class _PregnancyAppState extends State<PregnancyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shtatzania Ime',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      navigatorObservers: [
        analyticsService.getAnalyticsObserver(),
      ],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('sq', ''),
      ],
      home: const Scaffold(
        body: Center(
          child: Text('App started OK'),
        ),
      ),
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/main': (context) => const MainNavigationScreen(),
        '/calendar': (context) => const CalendarScreen(),
        '/favorites': (context) => const FavoritesScreen(),
        '/reminders': (context) => const RemindersScreen(),
        '/calculator': (context) => const CalculatorScreen(),
        '/ovulation': (context) => const OvulationCalculatorScreen(),
        '/photos': (context) => const PhotoGalleryScreen(),
        '/weight': (context) => const WeightTrackingScreen(),
        '/glucose': (context) => const GlucoseTrackingScreen(),
        '/bp': (context) => const BPTrackingScreen(),
        '/kick-counter': (context) => const KickCounterScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/privacy': (context) => const PrivacyPolicyScreen(),
        '/about': (context) => const AboutScreen(),
      },
    );
  }
}
