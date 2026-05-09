import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shtatzania_ime_new/services/notification_service.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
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
import 'package:shtatzania_ime_new/screens/tools/tools_screen.dart';
import 'package:shtatzania_ime_new/screens/tools/baby_info_screen.dart';
import 'package:shtatzania_ime_new/screens/tools/music_screen.dart';
import 'package:shtatzania_ime_new/screens/tools/vitamins_screen.dart';
import 'package:shtatzania_ime_new/screens/tools/exercises_screen.dart';
import 'package:shtatzania_ime_new/screens/tools/checklist_screen.dart';
import 'package:shtatzania_ime_new/screens/tools/nutrition_screen.dart';
import 'package:shtatzania_ime_new/screens/tools/symptoms_screen.dart';
import 'package:shtatzania_ime_new/screens/tools/checkups_screen.dart';
import 'package:shtatzania_ime_new/screens/tools/baby_names_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shtatzania_ime_new/services/analytics_service.dart';
import 'package:shtatzania_ime_new/services/auth_wrapper.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final analyticsService = AnalyticsService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Warning: .env file not found. Ensure it is created and added to assets.");
  }

  runApp(const PregnancyApp());
}

class PregnancyApp extends StatefulWidget {
  const PregnancyApp({super.key});

  @override
  State<PregnancyApp> createState() => _PregnancyAppState();
}

class _PregnancyAppState extends State<PregnancyApp> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    try {
      await Firebase.initializeApp();
      
      // Initialize Audio Context for iOS & Android
      // Fixed for audioplayers 6.x: Use AVAudioSessionOptions instead of AVAudioSessionCategoryOptions
      await AudioPlayer.global.setAudioContext(AudioContext(
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: const {
            AVAudioSessionOptions.mixWithOthers,
            AVAudioSessionOptions.defaultToSpeaker,
          },
        ),
        android: AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.assistanceSonification,
          audioFocus: AndroidAudioFocus.gain,
        ),
      ));

      await NotificationService().init();
      
      if (Platform.isIOS) {
        await Future.delayed(const Duration(seconds: 1));
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
      
      await AdService().init();
      analyticsService.logAppOpen();
    } catch (e) {
      debugPrint("App init error: $e");
    }

    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return MaterialApp(
        title: 'Shtatzania Ime',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.child_care, size: 80, color: Colors.pink),
                SizedBox(height: 20),
                Text("Po ngarkohet...", style: TextStyle(fontSize: 18)),
                SizedBox(height: 30),
                CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Shtatzania Ime',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      navigatorObservers: [
        analyticsService.getAnalyticsObserver(),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('sq', ''),
      ],
      home: const AuthWrapper(),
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
        '/tools': (context) => const ToolsScreen(),
        '/baby': (context) => const BabyInfoScreen(),
        '/music': (context) => const MusicScreen(),
        '/vitamins': (context) => const VitaminsScreen(),
        '/exercises': (context) => const ExercisesScreen(),
        '/checklist': (context) => const ChecklistScreen(),
        '/nutrition': (context) => const NutritionScreen(),
        '/symptoms': (context) => const SymptomsScreen(),
        '/checkups': (context) => const CheckupsScreen(),
        '/baby-names': (context) => const BabyNamesScreen(),
      },
    );
  }
}