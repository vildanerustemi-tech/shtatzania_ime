import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shtatzania_ime_new/services/auth_wrapper.dart';
import 'package:shtatzania_ime_new/services/update_service.dart';
import 'dart:async';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  final bool isInitialized;
  const SplashScreen({super.key, this.isInitialized = true});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOutBack),
      ),
    );

    _controller.forward();
    _navigateToNext();
  }

  _navigateToNext() async {
    // 1. Always show Splash Screen first (minimum 3 seconds)

    // 2. Wait for background services initialization
    while (!widget.isInitialized) {
      await Future.delayed(const Duration(milliseconds: 100));
    }

    if (!mounted) return;

    // 3. CHECK FOR UPDATES via Firebase Remote Config
    final canProceed = await UpdateService().checkForUpdates(context);
    if (!canProceed) return;

    if (!mounted) return;

    // 4. Determine next screen
    try {
      final prefs = await SharedPreferences.getInstance();
      final bool isFirstLaunch = prefs.getBool('is_first_launch') ?? true;
      final languageCode = prefs.getString('language_code');

      // Flow: New user (no language) -> Language Selection
      if (languageCode != 'sq' && languageCode != 'en') {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/language-selection');
        return;
      }

      // Flow: Authenticated user -> Home (handled inside AuthWrapper)
      // Flow: Unauthenticated with language -> Login/Signup (handled inside AuthWrapper)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AuthWrapper(isFirstLaunch: isFirstLaunch),
        ),
      );
    } catch (e) {
      debugPrint("SplashScreen navigation error: $e");
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AuthWrapper(isFirstLaunch: false),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox.expand(),
    );
  }
}
