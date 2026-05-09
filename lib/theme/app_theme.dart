import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFFE8A0BF); // Premium Soft Pink
  static const Color accentColor = Color(0xFFF4C2D7); // Soft Accent Pink
  static const Color goldAccent = Color(0xFFD8B26E); // Gold Accent
  static const Color backgroundColor = Color(0xFFFDF8F5); // Ultra Soft Cream
  static const Color surfaceColor = Colors.white;
  static const Color textPrimary = Color(0xFF4A3A3A); // Deep Warm Neutral
  static const Color textSecondary = Color(0xFF8E7C7C);

  static BoxShadow soft3DShadow = BoxShadow(
    color: primaryColor.withOpacity(0.08),
    blurRadius: 24,
    offset: const Offset(0, 8),
    spreadRadius: 0,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: accentColor,
        surface: surfaceColor,
        background: backgroundColor,
        onPrimary: Colors.white,
        onSurface: textPrimary,
        tertiary: goldAccent,
      ),
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimary, size: 22),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
          shadowColor: primaryColor.withOpacity(0.3),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ).copyWith(
          elevation: MaterialStateProperty.resolveWith<double>((states) {
            if (states.contains(MaterialState.pressed)) return 0;
            return 0;
          }),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: primaryColor.withOpacity(0.2), width: 1.5),
        ),
        hintStyle: TextStyle(color: textSecondary.withOpacity(0.5), fontSize: 15),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, letterSpacing: -1),
        titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w700, letterSpacing: -0.5),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
      ),
    );
  }

  static BoxDecoration soft3DCardDecoration = BoxDecoration(
    color: surfaceColor,
    borderRadius: BorderRadius.circular(26),
    boxShadow: [
      BoxShadow(
        color: const Color(0xFF000000).withOpacity(0.04),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: primaryColor.withOpacity(0.03),
        blurRadius: 10,
        offset: const Offset(0, -2),
      ),
    ],
  );
}
