import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:moja_bremenost/services/notification_service.dart';
import 'package:moja_bremenost/services/ad_service.dart';
import 'package:moja_bremenost/theme/app_theme.dart';
import 'package:moja_bremenost/screens/onboarding_screen.dart';
import 'package:moja_bremenost/screens/auth/login_screen.dart';
import 'package:moja_bremenost/screens/auth/signup_screen.dart';
import 'package:moja_bremenost/screens/auth/forgot_password_screen.dart';
import 'package:moja_bremenost/screens/main_navigation_screen.dart';
import 'package:moja_bremenost/screens/calendar/calendar_screen.dart';
import 'package:moja_bremenost/screens/favorites/favorites_screen.dart';
import 'package:moja_bremenost/screens/reminders/reminders_screen.dart';
import 'package:moja_bremenost/screens/calculator/calculator_screen.dart';
import 'package:moja_bremenost/screens/calculator/ovulation_calculator_screen.dart';
import 'package:moja_bremenost/screens/tracking/photo_gallery_screen.dart';
import 'package:moja_bremenost/screens/tracking/weight_tracking_screen.dart';
import 'package:moja_bremenost/screens/tracking/glucose_tracking_screen.dart';
import 'package:moja_bremenost/screens/tracking/bp_tracking_screen.dart';
import 'package:moja_bremenost/screens/tracking/kick_counter_screen.dart';
import 'package:moja_bremenost/screens/settings/settings_screen.dart';
import 'package:moja_bremenost/screens/settings/privacy_policy_screen.dart';
import 'package:moja_bremenost/screens/settings/about_screen.dart';
import 'package:moja_bremenost/screens/baby_screen.dart';
import 'package:moja_bremenost/screens/music_screen.dart';
import 'package:moja_bremenost/screens/vitamins_screen.dart';
import 'package:moja_bremenost/screens/exercises_screen.dart';
import 'package:moja_bremenost/screens/checklist_screen.dart';
import 'package:moja_bremenost/screens/nutrition_screen.dart';
import 'package:moja_bremenost/screens/symptoms_screen.dart';
import 'package:moja_bremenost/screens/ai/ai_assistant_screen.dart';
import 'package:moja_bremenost/screens/forum/forum_screen.dart';
import 'package:moja_bremenost/screens/placeholder_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:moja_bremenost/services/analytics_service.dart';
import 'package:moja_bremenost/services/auth_wrapper.dart';

final analyticsService = AnalyticsService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    await NotificationService().init();
    await AdService().init();
    analyticsService.logAppOpen();
  } catch (e) {
    debugPrint("App init error: $e");
  }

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
      title: 'Моја бременост',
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
        Locale('mk', ''),
      ],
      home: const AuthWrapper(),
      onGenerateRoute: (settings) {
        if (settings.name == '/baby') {
          final week = settings.arguments as int?;
          return MaterialPageRoute(
            builder: (context) => BabyScreen(initialWeek: week),
          );
        }
        return null;
      },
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
        '/music': (context) => const MusicScreen(),
        '/vitamins': (context) => const VitaminsScreen(),
        '/exercises': (context) => const ExercisesScreen(),
        '/checklist': (context) => const ChecklistScreen(),
        '/nutrition': (context) => const NutritionScreen(),
        '/symptoms': (context) => const SymptomsScreen(),
        '/ai': (context) => const AIAssistantScreen(),
        '/forum': (context) => const ForumScreen(),
        '/baby-names': (context) => const PlaceholderScreen(title: 'Имиња за бебиња'),
      },
    );
  }
}
