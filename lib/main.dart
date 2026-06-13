import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shtatzania_ime_new/firebase_options.dart';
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
import 'package:shtatzania_ime_new/screens/settings/contact_support_screen.dart';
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
import 'package:shtatzania_ime_new/screens/mom_baby/mom_baby_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/feeding_tracker_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/sleep_tracker_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/diaper_tracker_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/growth_tracker_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/vaccine_manager_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/memory_book_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/baby_health_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/menstrual_calendar_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/milestones_tracker_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/symptom_checker_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/postpartum_mental_health_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/recovery_tracker_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/breastfeeding_assistant_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/milestone_certificates_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/routine_planner_screen.dart';
import 'package:shtatzania_ime_new/screens/social/social_feed_screen.dart';
import 'package:shtatzania_ime_new/screens/social/tiktok_feed_screen.dart';
import 'package:shtatzania_ime_new/screens/social/create_post_screen.dart';
import 'package:shtatzania_ime_new/screens/premium/premium_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shtatzania_ime_new/services/analytics_service.dart';
import 'package:shtatzania_ime_new/services/auth_wrapper.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

final analyticsService = AnalyticsService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  bool isFirstLaunch = true;
  try {
    final prefs = await SharedPreferences.getInstance();
    isFirstLaunch = prefs.getBool('is_first_launch') ?? true;
    if (isFirstLaunch) {
      await prefs.setBool('is_first_launch', false);
    }
  } catch (e) {
    debugPrint("SharedPreferences error: $e");
  }

  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Warning: .env file not found.");
  }

  runApp(PregnancyApp(isFirstLaunch: isFirstLaunch));
}

class PregnancyApp extends StatefulWidget {
  final bool isFirstLaunch;
  const PregnancyApp({super.key, required this.isFirstLaunch});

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
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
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
            child: CircularProgressIndicator(),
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
      home: AuthWrapper(isFirstLaunch: widget.isFirstLaunch),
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
        '/contact': (context) => const ContactSupportScreen(),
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
        
        // Mom & Baby Premium Routes
        '/mom-baby': (context) => const MomBabyScreen(),
        '/feeding-tracker': (context) => const FeedingTrackerScreen(),
        '/sleep-tracker': (context) => const SleepTrackerScreen(),
        '/diaper-tracker': (context) => const DiaperTrackerScreen(),
        '/growth-tracker': (context) => const GrowthTrackerScreen(),
        '/vaccine-manager': (context) => const VaccineManagerScreen(),
        '/memory-book': (context) => const MemoryBookScreen(),
        '/baby-health': (context) => const BabyHealthScreen(),
        '/menstrual-calendar': (context) => const MenstrualCalendarScreen(),
        '/milestones': (context) => const MilestonesTrackerScreen(),
        '/symptom-checker': (context) => const SymptomCheckerScreen(),
        '/postpartum-mental-health': (context) => const PostpartumMentalHealthScreen(),
        '/recovery-tracker': (context) => const RecoveryTrackerScreen(),
        '/breastfeeding-assistant': (context) => const BreastfeedingAssistantScreen(),
        '/milestone-certificates': (context) => const MilestoneCertificatesScreen(),
        '/routine-planner': (context) => const RoutinePlannerScreen(),

        // Social Platform Routes
        '/social-feed': (context) => const SocialFeedScreen(),
        '/tiktok-feed': (context) => const TikTokFeedScreen(),
        '/create-post': (context) => const CreatePostScreen(),
        '/premium': (context) => const PremiumScreen(),
      },
    );
  }
}
