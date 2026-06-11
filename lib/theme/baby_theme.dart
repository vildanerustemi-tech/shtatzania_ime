import 'package:flutter/material.dart';

class BabyTheme {
  static const Color primary = Color(0xFFF48FB1); // Premium Rose
  static const Color secondary = Color(0xFFCE93D8); // Lavender
  static const Color accent = Color(0xFF90CAF9); // Baby Blue
  static const Color background = Colors.white;
  
  static const Color success = Color(0xFF81C784);
  static const Color warning = Color(0xFFFFB74D);
  static const Color error = Color(0xFFE57373);

  static const Color textPrimary = Color(0xFF1A1C1E);
  static const Color textSecondary = Color(0xFF74777F);

  static List<BoxShadow> premiumShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: secondary,
        tertiary: accent,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: textPrimary, size: 22),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: textPrimary, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1),
        titleLarge: TextStyle(color: textPrimary, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        titleMedium: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500, height: 1.4),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 14, height: 1.5),
        labelLarge: TextStyle(color: textSecondary, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5),
      ),
    );
  }

  static BoxDecoration get glassDecoration => BoxDecoration(
    color: Colors.white.withOpacity(0.7),
    borderRadius: BorderRadius.circular(28),
    border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5),
    boxShadow: premiumShadow,
  );
}
