import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';
class AIService {
  bool _firstTime = true;

  String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? "";

  Future<String> getResponse(
      String message, {
        int? week,
        int? day,
        List<Map<String, String>> history = const [],
      }) async {
    try {
      if (_apiKey.isEmpty) {
        return 'Gabim: API Key nuk u gjet. Ju lutem kontrolloni konfigurimin.';
      }

      final cleanMessage = message.trim();
      if (cleanMessage.isEmpty) {
        return 'Ju lutem shkruani një pyetje.';
      }

      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.none),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.none),
          SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.none),
          SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.none),

        ],
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topP: 0.95,
          topK: 40,
          maxOutputTokens: 500,
        ),
      );

      String context = '';
      if (week != null) {
        context = 'Përdoruesja është në javën e $week${day != null ? ' dhe ditën e $day' : ''}. ';
      }

      final isFirstMessage = _firstTime;
      _firstTime = false;

      final prompt = isFirstMessage
          ? '''
Ti je një asistent profesional për shtatzëninë. Ti je pjesë e aplikacionit "Shtatzania Ime" dhe flet gjithmonë në shqip.

RREGULLA:
- Përgjigju GJITHMONË në shqip
- Fillo me një përshëndetje të shkurtër
- Jep përgjigje të qarta dhe të dobishme
- Jep përgjigje 5-6 rreshta
- Mos bëj pyetje në fund
- Jep këshilla praktike
- MOS jep diagnozë mjekësore - sugjero të vizitojë mjekun

$context

Pyetja: $cleanMessage
'''
          : '''
Ti je një asistent profesional për shtatzëninë. Ti je pjesë e aplikacionit "Shtatzania Ime" dhe flet gjithmonë në shqip.

RREGULLA:
- Përgjigju GJITHMONË në shqip
- MOS përdor përshëndetje
- Jep përgjigje direkte dhe të qarta
- Jep përgjigje 5-6 rreshta
- Mos bëj pyetje në fund
- Jep këshilla praktike
- MOS jep diagnozë mjekësore - sugjero të vizitojë mjekun

$context

Pyetja: $cleanMessage
''';

      final response = await model.generateContent([
        Content.text(prompt),
      ]);

      final text = response.text;

      if (text == null || text.isEmpty) {
        return "Më vjen keq, nuk munda të gjeneroj një përgjigje për këtë pyetje. Ju lutem provoni ta riformuloni ndryshe ose pyesni diçka tjetër rreth shtatzënisë.";
      }

      return text;
    } catch (e) {
      debugPrint("AIService Error: $e");
      return "Ndodhi një gabim teknik. Ju lutem provoni përsëri në pak sekonda.";
    }
  }

  void resetConversation() {
    _firstTime = true;
  }
}