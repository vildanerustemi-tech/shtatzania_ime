import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shtatzania_ime_new/services/auth_wrapper.dart';
import 'package:shtatzania_ime_new/services/update_service.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  final bool isInitialized;
  const SplashScreen({super.key, this.isInitialized = true});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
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
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.8, curve: Curves.easeIn)),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.8, curve: Curves.easeOutBack)),
    );

    _controller.forward();
    _navigateToNext();
  }

  _navigateToNext() async {
    // 1. Always show Splash Screen first (minimum 3 seconds)
    await Future.delayed(const Duration(seconds: 3));
    
    // 2. Wait for background services initialization
    while (!widget.isInitialized) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    
    if (!mounted) return;

    // 3. CHECK FOR UPDATES via Firebase Remote Config
    final canProceed = await UpdateService().checkForUpdates(context);
    
    // If checkForUpdates returns false, it means a Force Update is active.
    // The dialog is already showing and blocking the UI.
    if (!canProceed) return;

    if (!mounted) return;

    // 4. Determine next screen
    try {
      final prefs = await SharedPreferences.getInstance();
      final bool isFirstLaunch = prefs.getBool('is_first_launch') ?? true;

      // Temporarily skip Language Selection and go directly to AuthWrapper
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AuthWrapper(isFirstLaunch: isFirstLaunch),
        ),
      );
    } catch (e) {
      debugPrint("SplashScreen navigation error: $e");
      // Fallback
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.15),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 60,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  'Shtatzania Ime',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: AppTheme.textPrimary,
                        fontSize: 32,
                        letterSpacing: -1,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Udhëtimi juaj i ëmbël',
                  style: TextStyle(
                    color: AppTheme.textSecondary.withOpacity(0.6),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 60),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
