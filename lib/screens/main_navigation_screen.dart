import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/screens/home/home_screen.dart';
import 'package:shtatzania_ime_new/screens/weeks/weekly_tracker_screen.dart';
import 'package:shtatzania_ime_new/screens/ai/ai_assistant_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/forum_screen.dart';
import 'package:shtatzania_ime_new/screens/profile/profile_screen.dart';
import 'package:shtatzania_ime_new/main.dart';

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
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
            analyticsService.logScreenView(_screenNames[index]);
          },
          backgroundColor: Colors.white,
          indicatorColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Kreu',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_view_week_outlined),
              selectedIcon: Icon(Icons.calendar_view_week),
              label: 'Javët',
            ),
            NavigationDestination(
              icon: Icon(Icons.assistant_outlined),
              selectedIcon: Icon(Icons.assistant),
              label: 'AI',
            ),
            NavigationDestination(
              icon: Icon(Icons.forum_outlined),
              selectedIcon: Icon(Icons.forum),
              label: 'Forum',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profili',
            ),
          ],
        ),
      ),
    );
  }
}
