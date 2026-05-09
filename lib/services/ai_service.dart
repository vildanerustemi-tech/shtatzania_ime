import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  static bool firstTime = true;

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
      );

      bool isFirstMessage = firstTime;
      firstTime = false;

      String context = '';
      if (week != null) {
        context =
            'Përdoruesja është në javën e $week${day != null ? ' dhe ditën e $day' : ''}. ';
      }


      final prompt = isFirstMessage
          ? '''
Ti je një asistent profesional për shtatzëninë.

RREGULLA:
- Përgjigju në shqip
- Fillo me një përshëndetje të shkurtër
- Jep përgjigje të qarta dhe të dobishme
- Jep përgjigje të mesme 5 ose 6 rreshta (jo shumë të gjata, jo shumë të shkurtra)
- Mos bëj shumë pyetje në fund
- Jep këshilla praktike
- Mos jep diagnozë mjekësore

$context

Pyetja: $cleanMessage
'''
          : '''
Ti je një asistent profesional për shtatzëninë.

RREGULLA:
- Përgjigju në shqip
- MOS përdor përshëndetje
- Jep përgjigje direkte dhe të qarta
- Jep përgjigje të shkurta 5 ose 6 rreshta (jo shumë të gjata, jo shumë të shkurtra)
- Mos bëj shumë pyetje në fund
- Jep këshilla praktike
- Mos jep diagnozë mjekësore

$context

Pyetja: $cleanMessage
''';

      final response = await model.generateContent([
        Content.text(prompt),
      ]);

      return response.text ?? "Nuk mora përgjigje nga asistenti.";
    } catch (e) {
      return "Ndodhi një gabim teknik. Ju lutem provoni përsëri.";
    }
  }
}
