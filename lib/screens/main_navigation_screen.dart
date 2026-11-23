import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/screens/home/home_screen.dart';
import 'package:shtatzania_ime_new/screens/weeks/weekly_tracker_screen.dart';
import 'package:shtatzania_ime_new/screens/ai/ai_assistant_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/forum_screen.dart';
import 'package:shtatzania_ime_new/screens/profile/profile_screen.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/mom_baby_screen.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/main.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/services/review_service.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  final BabyTrackerService _babyService = BabyTrackerService();
  bool _isInitialLoad = true;

  List<Widget> _getScreens(AppMode mode) {
    return [
      mode == AppMode.pregnancy ? const HomeScreen() : const MomBabyScreen(),
      mode == AppMode.pregnancy ? const WeeklyTrackerScreen() : const MomBabyScreen(),
      const AIAssistantScreen(),
      const ForumScreen(),
      const ProfileScreen(),
    ];
  }

  final List<String> _screenNames = [
    'Home',
    'Tracker',
    'AI Assistant',
    'Forum',
    'Profile',
  ];

  @override
  void initState() {
    super.initState();
    _handleStartupNavigation();
    analyticsService.logScreenView(_screenNames[_selectedIndex]);

    // Professional App Review Check
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          ReviewService().checkReview(context);
        }
      });
    });
  }

  Future<void> _handleStartupNavigation() async {
    // We no longer force Pregnancy Mode on startup to allow persistence.
    if (mounted) {
      setState(() {
        _isInitialLoad = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StreamBuilder<AppMode>(
      stream: _babyService.watchAppMode(),
      builder: (context, snapshot) {
        // Use the saved mode from Firestore, defaulting to Pregnancy if not yet loaded or missing
        final mode = snapshot.data ?? AppMode.pregnancy;
        final screens = _getScreens(mode);
        final isBaby = mode == AppMode.baby;

        return Scaffold(
          body: screens[_selectedIndex],
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
                child: NavigationBarTheme(
                  data: NavigationBarThemeData(
                    indicatorColor: (isBaby ? BabyTheme.primary : AppTheme.primaryColor).withOpacity(0.12),
                    labelTextStyle: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isBaby ? BabyTheme.primary : AppTheme.primaryColor,
                        );
                      }
                      return const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textSecondary,
                      );
                    }),
                    iconTheme: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return IconThemeData(color: isBaby ? BabyTheme.primary : AppTheme.primaryColor, size: 26);
                      }
                      return const IconThemeData(color: AppTheme.textSecondary, size: 24);
                    }),
                  ),
                  child: NavigationBar(
                    height: 65,
                    elevation: 0,
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) {
                      setState(() => _selectedIndex = index);
                      analyticsService.logScreenView(_screenNames[index]);
                    },
                    backgroundColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.home_outlined),
                        selectedIcon: const Icon(Icons.home_rounded),
                        label: l10n.home,
                      ),
                      NavigationDestination(
                        icon: Icon(isBaby ? Icons.child_care_outlined : Icons.calendar_today_outlined),
                        selectedIcon: Icon(isBaby ? Icons.child_care_rounded : Icons.calendar_today_rounded),
                        label: isBaby ? l10n.baby : l10n.weeks,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.auto_awesome_outlined),
                        selectedIcon: const Icon(Icons.auto_awesome_rounded),
                        label: l10n.ai,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.forum_outlined),
                        selectedIcon: const Icon(Icons.forum_rounded),
                        label: l10n.forum,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.person_outline_rounded),
                        selectedIcon: const Icon(Icons.person_rounded),
                        label: l10n.profile,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
