import 'package:flutter/foundation.dart';

class AppConfig {
  static const String _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _firebaseKey = String.fromEnvironment('FIREBASE_KEY');
  static const String _otherKey = String.fromEnvironment('OTHER_KEY');

  /// Getter for Gemini API Key
  static String get geminiApiKey {
    return _geminiApiKey;
  }

  /// Getter for Firebase Key
  static String get firebaseKey => _firebaseKey;

  /// Getter for Other Key
  static String get otherKey => _otherKey;

  /// Log status (Placeholder for potential non-sensitive initialization logs)
  static void logStatus() {
    // Debug logging removed for production
  }
}
