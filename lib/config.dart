import 'package:flutter/foundation.dart';

class AppConfig {
  // Correct syntax: const constructor without defaultValue 
  // It will default to an empty string if the key is missing at build time.
  static const String _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _firebaseKey = String.fromEnvironment('FIREBASE_KEY');
  static const String _otherKey = String.fromEnvironment('OTHER_KEY');

  /// Getter for Gemini API Key
  static String get geminiApiKey {
    if (_geminiApiKey.isEmpty) {
      // Always log if missing, even in release for debugging
      debugPrint("CRITICAL: GEMINI_API_KEY is missing in AppConfig!");
    }
    return _geminiApiKey;
  }

  /// Getter for Firebase Key
  static String get firebaseKey => _firebaseKey;

  /// Getter for Other Key
  static String get otherKey => _otherKey;

  /// Log status at startup
  static void logStatus() {
    // Removed kDebugMode check to ensure visibility in CI/CD release logs
    debugPrint("--- Compile-time Environment Configuration ---");
    debugPrint("GEMINI_API_KEY: ${_geminiApiKey.isNotEmpty ? 'OK (${_geminiApiKey.length} chars)' : 'MISSING'}");
    debugPrint("FIREBASE_KEY: ${_firebaseKey.isNotEmpty ? 'OK' : 'MISSING'}");
    debugPrint("OTHER_KEY: ${_otherKey.isNotEmpty ? 'OK' : 'MISSING'}");
    debugPrint("GEMINI KEY LENGTH: ${_geminiApiKey.length}");
    debugPrint("GEMINI KEY PRESENT: ${_geminiApiKey.isNotEmpty}");
    debugPrint("---------------------------------------------");
  }
}
