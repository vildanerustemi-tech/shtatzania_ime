import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/screens/main_navigation_screen.dart';
import 'package:shtatzania_ime_new/screens/onboarding_screen.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasData) {
          return const MainNavigationScreen();
        }
        
        return const OnboardingScreen();
      },
    );
  }
}
