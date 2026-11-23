import 'package:shtatzania_ime_new/screens/premium/premium_screen.dart';
import 'package:shtatzania_ime_new/screens/premium/revenuecat_paywall_screen.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shtatzania_ime_new/services/revenuecat_auth_sync.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/firebase_options.dart';
import 'package:shtatzania_ime_new/services/notification_service.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/services/update_service.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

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
import 'package:shtatzania_ime_new/screens/mom_baby/achievements_screen.dart';
import 'package:shtatzania_ime_new/screens/social/social_feed_screen.dart';
import 'package:shtatzania_ime_new/screens/social/tiktok_feed_screen.dart';
import 'package:shtatzania_ime_new/screens/social/create_post_screen.dart';

import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:shtatzania_ime_new/services/locale_provider.dart';
import 'package:shtatzania_ime_new/screens/language_selection_screen.dart';
import 'package:shtatzania_ime_new/screens/onboarding_screen.dart';
import 'package:shtatzania_ime_new/services/analytics_service.dart';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shtatzania_ime_new/config.dart';
import 'package:shtatzania_ime_new/screens/splash_screen.dart';
// Import AI Features
import 'package:shtatzania_ime_new/features/ai_pregnancy_scan/data/services/ai_scan_service.dart';
import 'package:shtatzania_ime_new/features/ai_pregnancy_scan/data/repositories/pregnancy_scan_repository_impl.dart';
import 'package:shtatzania_ime_new/features/ai_pregnancy_scan/domain/usecases/analyze_document_usecase.dart';
import 'package:shtatzania_ime_new/features/ai_pregnancy_scan/domain/usecases/get_scan_history_usecase.dart';
import 'package:shtatzania_ime_new/features/ai_pregnancy_scan/presentation/controllers/ai_scan_controller.dart';
import 'package:shtatzania_ime_new/features/ai_pregnancy_scan/presentation/screens/ai_pregnancy_scan_screen.dart';

import 'package:shtatzania_ime_new/features/ai_baby_names/data/services/ai_name_service.dart';
import 'package:shtatzania_ime_new/features/ai_baby_names/data/repositories/baby_name_repository_impl.dart';
import 'package:shtatzania_ime_new/features/ai_baby_names/domain/usecases/generate_names_usecase.dart';
import 'package:shtatzania_ime_new/features/ai_baby_names/domain/usecases/favorite_names_usecases.dart';
import 'package:shtatzania_ime_new/features/ai_baby_names/presentation/controllers/baby_names_controller.dart';
import 'package:shtatzania_ime_new/features/ai_baby_names/presentation/screens/ai_baby_names_screen.dart';

import 'package:shtatzania_ime_new/features/hospital_bag_ai/data/services/ai_hospital_bag_service.dart';
import 'package:shtatzania_ime_new/features/hospital_bag_ai/data/repositories/hospital_bag_repository_impl.dart';
import 'package:shtatzania_ime_new/features/hospital_bag_ai/domain/usecases/hospital_bag_usecases.dart';
import 'package:shtatzania_ime_new/features/hospital_bag_ai/presentation/controllers/hospital_bag_controller.dart';
import 'package:shtatzania_ime_new/features/hospital_bag_ai/presentation/screens/hospital_bag_main_screen.dart';

import 'package:shtatzania_ime_new/features/pregnancy_journey_replay/data/services/ai_journey_service.dart';
import 'package:shtatzania_ime_new/features/pregnancy_journey_replay/data/repositories/pregnancy_journey_repository_impl.dart';
import 'package:shtatzania_ime_new/features/pregnancy_journey_replay/domain/usecases/journey_usecases.dart';
import 'package:shtatzania_ime_new/features/pregnancy_journey_replay/presentation/controllers/journey_controller.dart';
import 'package:shtatzania_ime_new/features/pregnancy_journey_replay/presentation/screens/pregnancy_journey_screen.dart';

import 'package:shtatzania_ime_new/features/ai_baby_shopping_assistant/data/services/ai_shopping_service.dart';
import 'package:shtatzania_ime_new/features/ai_baby_shopping_assistant/data/repositories/shopping_repository_impl.dart';
import 'package:shtatzania_ime_new/features/ai_baby_shopping_assistant/domain/usecases/shopping_usecases.dart';
import 'package:shtatzania_ime_new/features/ai_baby_shopping_assistant/presentation/controllers/shopping_controller.dart';
import 'package:shtatzania_ime_new/features/ai_baby_shopping_assistant/presentation/screens/ai_baby_shopping_main_screen.dart';

import 'package:shtatzania_ime_new/features/baby_memory_book/data/services/ai_memory_service.dart';
import 'package:shtatzania_ime_new/features/baby_memory_book/data/repositories/baby_memory_repository_impl.dart';
import 'package:shtatzania_ime_new/features/baby_memory_book/domain/usecases/memory_usecases.dart';
import 'package:shtatzania_ime_new/features/baby_memory_book/presentation/controllers/memory_book_controller.dart';
import 'package:shtatzania_ime_new/features/baby_memory_book/presentation/screens/baby_memory_book_screen.dart'
    as ai_memory;

import 'package:shtatzania_ime_new/features/ai_mood_tracker/data/services/mood_service.dart';
import 'package:shtatzania_ime_new/features/ai_mood_tracker/data/repositories/mood_repository_impl.dart';
import 'package:shtatzania_ime_new/features/ai_mood_tracker/domain/usecases/mood_usecases.dart';
import 'package:shtatzania_ime_new/features/ai_mood_tracker/presentation/controllers/mood_controller.dart';
import 'package:shtatzania_ime_new/features/ai_mood_tracker/presentation/screens/mood_tracker_screen.dart';

import 'package:shtatzania_ime_new/features/ai_nutrition_coach/data/services/ai_nutrition_service.dart';
import 'package:shtatzania_ime_new/features/ai_nutrition_coach/data/repositories/nutrition_repository_impl.dart';
import 'package:shtatzania_ime_new/features/ai_nutrition_coach/domain/usecases/nutrition_usecases.dart';
import 'package:shtatzania_ime_new/features/ai_nutrition_coach/presentation/controllers/nutrition_controller.dart';
import 'package:shtatzania_ime_new/features/ai_nutrition_coach/presentation/screens/ai_nutrition_main_screen.dart';

final analyticsService = AnalyticsService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    if (!e.toString().contains('duplicate-app')) {
      debugPrint('Firebase initialization failed: $e');
      rethrow;
    }
  }

  // Firebase App Check
  await FirebaseAppCheck.instance.activate(
    androidProvider: kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
    appleProvider: kDebugMode ? AppleProvider.debug : AppleProvider.appAttestWithDeviceCheckFallback,
  );

  // Surface debug token to facilitate Firebase Console registration
  if (kDebugMode && !kIsWeb) {
    try {
      final token = await FirebaseAppCheck.instance.getToken();
      debugPrint('--- APP CHECK DEBUG TOKEN ---');
      debugPrint(token);
      debugPrint('Register this token in Firebase Console > App Check > Debug Tokens');
      debugPrint('------------------------------');
    } catch (e) {
      debugPrint('App Check Token extraction failed: $e');
    }
  }

  AppConfig.logStatus();
  bool isFirstLaunch = true;
  bool languageSelected = false;
  try {
    final prefs = await SharedPreferences.getInstance();
    isFirstLaunch = prefs.getBool('is_first_launch') ?? true;
    final languageCode = prefs.getString('language_code');
    languageSelected = languageCode != null;
  } catch (e) {
    debugPrint("SharedPreferences error: $e");
  }

  if (!kIsWeb) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      await Purchases.configure(
        PurchasesConfiguration('goog_yZCIRBIdkURKFnYGhiABUWuuHUK'),
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      await Purchases.configure(
        PurchasesConfiguration('appl_XkiMiMPeIzMgVCvjskxLPvnNqyq'),
      );
    }
  }
  RevenueCatAuthSync.start();

  runApp(
    ChangeNotifierProvider(
      create: (context) => LocaleProvider(),
      child: PregnancyApp(
        isFirstLaunch: isFirstLaunch,
        languageSelected: languageSelected,
      ),
    ),
  );
}
// Rest of the file remains same...
class PregnancyApp extends StatefulWidget {
  final bool isFirstLaunch;
  final bool languageSelected;
  const PregnancyApp({
    super.key,
    required this.isFirstLaunch,
    required this.languageSelected,
  });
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
      await UpdateService().init();
    } catch (e) {
      debugPrint('UpdateService init error: $e');
    }

    try {
      await NotificationService().init();
    } catch (e) {
      debugPrint('NotificationService init error: $e');
    }

    if (Platform.isIOS) {
      try {
        await Future.delayed(const Duration(seconds: 1));
        await AppTrackingTransparency.requestTrackingAuthorization();
      } catch (e) {
        debugPrint('Tracking authorization error: $e');
      }
    }

    try {
      await AdService().init();
      debugPrint('AdMob initialized successfully');
    } catch (e) {
      debugPrint('AdMob initialization error: $e');
    }

    try {
      analyticsService.logAppOpen();
    } catch (e) {
      debugPrint('Analytics app open error: $e');
    }

    if (mounted) setState(() => _isInitialized = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    final localeProvider = Provider.of<LocaleProvider>(context);

    return MultiProvider(
      providers: [
        // --- Services ---
        Provider(create: (_) => AIScanService()),
        Provider(create: (_) => AINameService()),
        Provider(create: (_) => AIHospitalBagService()),
        Provider(create: (_) => AIJourneyService()),
        Provider(create: (_) => AIShoppingService()),
        Provider(create: (_) => AIMemoryService()),
        Provider(create: (_) => MoodService()),
        Provider(create: (_) => AINutritionService()),

        // --- Repositories ---
        Provider(
          create: (context) =>
              PregnancyScanRepositoryImpl(context.read<AIScanService>()),
        ),
        Provider(
          create: (context) =>
              BabyNameRepositoryImpl(context.read<AINameService>()),
        ),
        Provider(
          create: (context) =>
              HospitalBagRepositoryImpl(context.read<AIHospitalBagService>()),
        ),
        Provider(
          create: (context) =>
              PregnancyJourneyRepositoryImpl(context.read<AIJourneyService>()),
        ),
        Provider(
          create: (context) =>
              ShoppingRepositoryImpl(context.read<AIShoppingService>()),
        ),
        Provider(
          create: (context) =>
              BabyMemoryRepositoryImpl(context.read<AIMemoryService>()),
        ),
        Provider(
          create: (context) => MoodRepositoryImpl(context.read<MoodService>()),
        ),
        Provider(
          create: (context) =>
              NutritionRepositoryImpl(context.read<AINutritionService>()),
        ),

        // --- Use Cases ---
        Provider(
          create: (context) => PregnancyScanAnalyzeUseCase(
            context.read<PregnancyScanRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => PregnancyScanGetHistoryUseCase(
            context.read<PregnancyScanRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) =>
              GenerateBabyNamesUseCase(context.read<BabyNameRepositoryImpl>()),
        ),
        Provider(
          create: (context) => GetFavoriteBabyNamesUseCase(
            context.read<BabyNameRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => ToggleFavoriteBabyNameUseCase(
            context.read<BabyNameRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => GenerateHospitalBagUseCase(
            context.read<HospitalBagRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) =>
              GetHospitalBagUseCase(context.read<HospitalBagRepositoryImpl>()),
        ),
        Provider(
          create: (context) => UpdateHospitalBagUseCase(
            context.read<HospitalBagRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) =>
              SaveHospitalBagUseCase(context.read<HospitalBagRepositoryImpl>()),
        ),
        Provider(
          create: (context) => JourneyAddMemoryUseCase(
            context.read<PregnancyJourneyRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => JourneyGetMemoriesUseCase(
            context.read<PregnancyJourneyRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => JourneyGenerateReplayUseCase(
            context.read<PregnancyJourneyRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => JourneyGetReplaysUseCase(
            context.read<PregnancyJourneyRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => JourneyDeleteMemoryUseCase(
            context.read<PregnancyJourneyRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => ShoppingAnalyzeProductUseCase(
            context.read<ShoppingRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => ShoppingGetScanHistoryUseCase(
            context.read<ShoppingRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => ShoppingToggleFavoriteScanUseCase(
            context.read<ShoppingRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) =>
              ShoppingGetListUseCase(context.read<ShoppingRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              ShoppingAddItemUseCase(context.read<ShoppingRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              ShoppingUpdateItemUseCase(context.read<ShoppingRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              ShoppingDeleteItemUseCase(context.read<ShoppingRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              BabyMemoryGetUseCase(context.read<BabyMemoryRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              BabyMemoryAddUseCase(context.read<BabyMemoryRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              BabyMemoryDeleteUseCase(context.read<BabyMemoryRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              AddMoodEntryUseCase(context.read<MoodRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              GetMoodEntriesUseCase(context.read<MoodRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              GetAIEmotionalSupportUseCase(context.read<MoodRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              DeleteMoodEntryUseCase(context.read<MoodRepositoryImpl>()),
        ),
        Provider(
          create: (context) => GetDailyNutritionPlanUseCase(
            context.read<NutritionRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) =>
              AnalyzeFoodPhotoUseCase(context.read<NutritionRepositoryImpl>()),
        ),
        Provider(
          create: (context) =>
              GenerateRecipeUseCase(context.read<NutritionRepositoryImpl>()),
        ),
        Provider(
          create: (context) => SaveNutritionEntryUseCase(
            context.read<NutritionRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => GetNutritionEntriesUseCase(
            context.read<NutritionRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => GetNutritionProfileUseCase(
            context.read<NutritionRepositoryImpl>(),
          ),
        ),
        Provider(
          create: (context) => SaveNutritionProfileUseCase(
            context.read<NutritionRepositoryImpl>(),
          ),
        ),

        // --- Controllers ---
        ChangeNotifierProvider(
          create: (context) => AIScanController(
            analyzeDocumentUseCase: context.read<PregnancyScanAnalyzeUseCase>(),
            getScanHistoryUseCase: context
                .read<PregnancyScanGetHistoryUseCase>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => BabyNamesController(
            generateNamesUseCase: context.read<GenerateBabyNamesUseCase>(),
            getFavoritesUseCase: context.read<GetFavoriteBabyNamesUseCase>(),
            toggleFavoriteUseCase: context
                .read<ToggleFavoriteBabyNameUseCase>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => HospitalBagController(
            generateUseCase: context.read<GenerateHospitalBagUseCase>(),
            getUseCase: context.read<GetHospitalBagUseCase>(),
            updateUseCase: context.read<UpdateHospitalBagUseCase>(),
            saveUseCase: context.read<SaveHospitalBagUseCase>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => JourneyController(
            addMemoryUseCase: context.read<JourneyAddMemoryUseCase>(),
            getMemoriesUseCase: context.read<JourneyGetMemoriesUseCase>(),
            generateReplayUseCase: context.read<JourneyGenerateReplayUseCase>(),
            getReplaysUseCase: context.read<JourneyGetReplaysUseCase>(),
            deleteMemoryUseCase: context.read<JourneyDeleteMemoryUseCase>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => ShoppingController(
            analyzeProductUseCase: context
                .read<ShoppingAnalyzeProductUseCase>(),
            getScanHistoryUseCase: context
                .read<ShoppingGetScanHistoryUseCase>(),
            toggleFavoriteScanUseCase: context
                .read<ShoppingToggleFavoriteScanUseCase>(),
            getShoppingListUseCase: context.read<ShoppingGetListUseCase>(),
            addShoppingItemUseCase: context.read<ShoppingAddItemUseCase>(),
            updateShoppingItemUseCase: context
                .read<ShoppingUpdateItemUseCase>(),
            deleteShoppingItemUseCase: context
                .read<ShoppingDeleteItemUseCase>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => MemoryBookController(
            getMemoriesUseCase: context.read<BabyMemoryGetUseCase>(),
            addMemoryUseCase: context.read<BabyMemoryAddUseCase>(),
            deleteMemoryUseCase: context.read<BabyMemoryDeleteUseCase>(),
            repository: context.read<BabyMemoryRepositoryImpl>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => MoodController(
            addMoodEntryUseCase: context.read<AddMoodEntryUseCase>(),
            getMoodEntriesUseCase: context.read<GetMoodEntriesUseCase>(),
            getAIEmotionalSupportUseCase: context
                .read<GetAIEmotionalSupportUseCase>(),
            deleteMoodEntryUseCase: context.read<DeleteMoodEntryUseCase>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => NutritionController(
            getDailyNutritionPlanUseCase: context
                .read<GetDailyNutritionPlanUseCase>(),
            analyzeFoodPhotoUseCase: context.read<AnalyzeFoodPhotoUseCase>(),
            generateRecipeUseCase: context.read<GenerateRecipeUseCase>(),
            saveNutritionEntryUseCase: context
                .read<SaveNutritionEntryUseCase>(),
            getNutritionEntriesUseCase: context
                .read<GetNutritionEntriesUseCase>(),
            getNutritionProfileUseCase: context
                .read<GetNutritionProfileUseCase>(),
            saveNutritionProfileUseCase: context
                .read<SaveNutritionProfileUseCase>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Shtatzania Ime',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        locale: localeProvider.locale ?? const Locale('sq'),
        navigatorObservers: [analyticsService.getAnalyticsObserver()],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SplashScreen(isInitialized: _isInitialized),
        routes: {
          '/language-selection': (context) => const LanguageSelectionScreen(),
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
          '/baby-names': (context) => const AIBabyNamesScreen(),
          '/mom-baby': (context) => const MomBabyScreen(),
          '/feeding-tracker': (context) => const FeedingTrackerScreen(),
          '/sleep-tracker': (context) => const SleepTrackerScreen(),
          '/diaper-tracker': (context) => const DiaperTrackerScreen(),
          '/bottom-sheet': (context) => const Scaffold(
            body: Center(child: Text('Placeholder')),
          ), // Placeholder if needed
          '/growth-tracker': (context) => const GrowthTrackerScreen(),
          '/vaccine-manager': (context) => const VaccineManagerScreen(),
          '/memory-book': (context) => const MemoryBookScreen(),
          '/baby-health': (context) => const BabyHealthScreen(),
          '/menstrual-calendar': (context) => const MenstrualCalendarScreen(),
          '/milestones': (context) => const MilestonesTrackerScreen(),
          '/symptom-checker': (context) => const SymptomCheckerScreen(),
          '/postpartum-mental-health': (context) =>
              const PostpartumMentalHealthScreen(),
          '/recovery-tracker': (context) => const RecoveryTrackerScreen(),
          '/breastfeeding-assistant': (context) =>
              const BreastfeedingAssistantScreen(),
          '/milestone-certificates': (context) =>
              const MilestoneCertificatesScreen(),
          '/achievements': (context) => const AchievementsScreen(),
          '/routine-planner': (context) => const RoutinePlannerScreen(),
          '/social-feed': (context) => const SocialFeedScreen(),
          '/tiktok-feed': (context) => const TikTokFeedScreen(),
          '/create-post': (context) => const CreatePostScreen(),
          '/premium': (context) =>
              Localizations.localeOf(context).languageCode == 'sq'
              ? const PremiumScreen()
              : const RevenueCatPaywallScreen(),

          '/ai-scan': (context) => const AIPregnancyScanScreen(currentWeek: 0),
          '/ai-baby-names': (context) => const AIBabyNamesScreen(),
          '/hospital-bag': (context) => const HospitalBagMainScreen(),
          '/journey-replay': (context) => const PregnancyJourneyScreen(),
          '/ai-shopping': (context) => const AIBabyShoppingMainScreen(),
          '/baby-memory-book': (context) =>
              const ai_memory.BabyMemoryBookScreen(),
          '/ai-mood-tracker': (context) => const MoodTrackerScreen(),
          '/ai-nutrition': (context) => const AINutritionMainScreen(),
        },
      ),
    );
  }
}
