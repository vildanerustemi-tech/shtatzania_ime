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

      // Using gemini-1.5-flash for faster, more cost-effective, and reliable responses
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
        safetySettings: [
          SafetySetting(
            HarmCategory.harassment,
            HarmBlockThreshold.medium,
          ),
          SafetySetting(
            HarmCategory.hateSpeech,
            HarmBlockThreshold.medium,
          ),
          SafetySetting(
            HarmCategory.sexuallyExplicit,
            HarmBlockThreshold.medium,
          ),
          SafetySetting(
            HarmCategory.dangerousContent,
            HarmBlockThreshold.medium,
          ),
        ],
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topP: 0.95,
          topK: 40,
          maxOutputTokens: 400,
        ),
      );

      String context = '';

      if (week != null) {
        context = 'Përdoruesja është në javën e $week${day != null ? ' dhe ditën e $day' : ''} të shtatzënisë.';
      }

      final isFirstMessage = _firstTime;
      _firstTime = false;

      final prompt = isFirstMessage
          ? '''
Ti je një asistent profesional dhe i ngrohtë për shtatzëninë. 
Ti je pjesë e aplikacionit "Shtatzania Ime" dhe përgjigjesh gjithmonë në gjuhën shqipe.

RREGULLAT:
1. Përgjigju gjithmonë në shqip.
2. Përdor ton të qetë, mbështetës dhe pozitiv.
3. Jep përgjigje të shkurtra dhe të qarta (maksimumi 5-6 fjali).
4. Mos jep diagnoza mjekësore.
5. Për simptoma serioze sugjero konsultim me mjekun.
6. Nëse përmendet:
- gjakderdhje
- dhimbje të forta
- mungesë e lëvizjeve të bebes
këshillo kontakt urgjent me mjekun.
7. Mos përdor gjuhë frikësuese.
8. Fillo me një përshëndetje të shkurtër.

$context

Pyetja:
$cleanMessage
'''
          : '''
Ti je një asistent profesional dhe i ngrohtë për shtatzëninë.
Përgjigju gjithmonë në shqip.

RREGULLAT:
1. Jep përgjigje të qarta dhe të shkurtra.
2. Mos përdor përshëndetje.
3. Mos jep diagnoza mjekësore.
4. Sugjero konsultë me mjekun për simptoma shqetësuese.
5. Mbaj ton të qetë dhe mbështetës.
6. Maksimumi 5-6 fjali.

$context

Pyetja:
$cleanMessage
''';

      final response = await model.generateContent([
        Content.text(prompt),
      ]).timeout(
        const Duration(seconds: 30),
      );

      final text = response.text?.trim();

      if (text == null || text.isEmpty) {
        return "Nuk munda të gjeneroj një përgjigje për momentin. Ju lutem provoni përsëri.";
      }

      return text;
    } catch (e) {
      debugPrint("AIService Error: $e");

      if (e.toString().contains('timeout')) {
        return "Përgjigjja po vonon. Ju lutem provoni përsëri.";
      }

      if (e.toString().contains('SocketException')) {
        return "Nuk ka lidhje me internetin. Kontrolloni rrjetin dhe provoni përsëri.";
      }

      return "Ndodhi një gabim teknik. Ju lutem provoni përsëri pas pak sekondash.";
    }
  }

  void resetConversation() {
    _firstTime = true;
  }
}
