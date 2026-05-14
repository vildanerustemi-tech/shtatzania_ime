import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/screens/home/home_screen.dart';
import 'package:shtatzania_ime_new/screens/weeks/weekly_tracker_screen.dart';
import 'package:shtatzania_ime_new/screens/ai/ai_assistant_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/forum_screen.dart';
import 'package:shtatzania_ime_new/screens/profile/profile_screen.dart';
import 'package:shtatzania_ime_new/main.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const WeeklyTrackerScreen(),
    const AIAssistantScreen(),
    const ForumScreen(),
    const ProfileScreen(),
  ];

  final List<String> _screenNames = [
    'Home',
    'Weekly Tracker',
    'AI Assistant',
    'Forum',
    'Profile',
  ];

  @override
  void initState() {
    super.initState();
    analyticsService.logScreenView(_screenNames[_selectedIndex]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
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
                indicatorColor: AppTheme.primaryColor.withOpacity(0.12),
                labelTextStyle: MaterialStateProperty.resolveWith((states) {
                  if (states.contains(MaterialState.selected)) {
                    return const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor,
                    );
                  }
                  return const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  );
                }),
                iconTheme: MaterialStateProperty.resolveWith((states) {
                  if (states.contains(MaterialState.selected)) {
                    return const IconThemeData(color: AppTheme.primaryColor, size: 26);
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
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Kreu',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.calendar_today_outlined),
                    selectedIcon: Icon(Icons.calendar_today_rounded),
                    label: 'Javët',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.auto_awesome_outlined),
                    selectedIcon: Icon(Icons.auto_awesome_rounded),
                    label: 'AI',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.forum_outlined),
                    selectedIcon: Icon(Icons.forum_rounded),
                    label: 'Forum',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'Profili',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
