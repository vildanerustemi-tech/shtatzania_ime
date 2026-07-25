import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- 2026 Premium Color System ---
  // A sophisticated palette using "Blush Pink", "Deep Slate", and "Champagne Gold"
  static const Color primaryColor = Color(0xFFFF85A1); // Modern Blush
  static const Color secondaryColor = Color(0xFF918AEC); // AI & Intelligence Purple
  static const Color accentColor = Color(0xFFFDB5D1); // Soft Glow
  static const Color goldAccent = Color(0xFFD4AF37); // Refined Gold
  
  static const Color backgroundColor = Color(0xFFFFF9FB); // Clean Wellness White
  static const Color surfaceColor = Colors.white;
  
  static const Color textPrimary = Color(0xFF2D2D2D); // Deep Slate
  static const Color textSecondary = Color(0xFF6E6E6E); // Soft Slate
  static const Color textTertiary = Color(0xFFAAAAAA); // Muted Slate

  // Modern Shadows - Deep and soft
  static BoxShadow softShadow = BoxShadow(
    color: const Color(0xFF4A3A3A).withOpacity(0.06),
    blurRadius: 30,
    offset: const Offset(0, 12),
  );

  static BoxShadow primaryShadow = BoxShadow(
    color: primaryColor.withOpacity(0.25),
    blurRadius: 20,
    offset: const Offset(0, 8),
  );

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        background: backgroundColor,
        onPrimary: Colors.white,
        onSurface: textPrimary,
        tertiary: goldAccent,
        error: const Color(0xFFFF5252),
      ),
      scaffoldBackgroundColor: backgroundColor,
      
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: textPrimary, size: 22),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 60),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),

      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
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
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
        hintStyle: TextStyle(color: textTertiary.withOpacity(0.7), fontSize: 15),
      ),

      textTheme: baseTextTheme.copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
          color: textPrimary, fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: -1.5,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          color: textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          color: textPrimary, fontSize: 17, fontWeight: FontWeight.w700,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          color: textPrimary, fontSize: 16, height: 1.6, fontWeight: FontWeight.w500,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          color: textSecondary, fontSize: 14, height: 1.5, fontWeight: FontWeight.w500,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          color: textSecondary, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1,
        ),
      ),
    );
  }

  // Helper decorations for modern containers
  static BoxDecoration softCardDecoration = BoxDecoration(
    color: surfaceColor,
    borderRadius: BorderRadius.circular(32),
    boxShadow: [softShadow],
  );

  static BoxDecoration glassDecoration = BoxDecoration(
    color: Colors.white.withOpacity(0.6),
    borderRadius: BorderRadius.circular(32),
    border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5),
  );
}
