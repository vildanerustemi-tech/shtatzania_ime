import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/screens/onboarding_screen.dart';
import 'package:shtatzania_ime_new/screens/main_navigation_screen.dart';
import 'package:shtatzania_ime_new/screens/auth/signup_screen.dart';
import 'package:shtatzania_ime_new/screens/auth/login_screen.dart';

class AuthWrapper extends StatelessWidget {
  final bool isFirstLaunch;
  const AuthWrapper({super.key, required this.isFirstLaunch});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return const MainNavigationScreen();
        }

        if (isFirstLaunch) {
          return const SignupScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
