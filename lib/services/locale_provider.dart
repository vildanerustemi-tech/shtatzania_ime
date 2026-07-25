import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  // Temporarily force Albanian (sq) and disable language selection
  final Locale _locale = const Locale('sq');

  Locale get locale => _locale;

  LocaleProvider() {
    // _loadLocale();
  }

  // Future<void> _loadLocale() async {
  //   try {
  //     final prefs = await SharedPreferences.getInstance();
  //     final languageCode = prefs.getString('language_code');
  //     if (languageCode != null) {
  //       _locale = Locale(languageCode);
  //       notifyListeners();
  //     }
  //   } catch (e) {
  //     debugPrint('Error loading locale: $e');
  //   }
  // }

  Future<void> setLocale(Locale locale) async {
    // Temporarily disabled
    return;
    
    // if (!['en', 'sq'].contains(locale.languageCode)) return;
    
    // _locale = locale;
    // notifyListeners();

    // try {
    //   final prefs = await SharedPreferences.getInstance();
    //   await prefs.setString('language_code', locale.languageCode);
    // } catch (e) {
    //   debugPrint('Error saving locale: $e');
    // }
  }
}
