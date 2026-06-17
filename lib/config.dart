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
    debugPrint("GEMINI_API_KEY length: ${_geminiApiKey.length}");
    debugPrint("GEMINI_API_KEY empty: ${_geminiApiKey.isEmpty}");
  }
}
