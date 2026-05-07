import 'dart:async';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  static bool firstTime = true;

  // Krijo API key të ri sepse këtë e ke ekspozuar
  final String _apiKey = "AIzaSyAK7c6oXBNLaYyO5MtdpYOt47WpOpZwxDU";

  Future<String> getResponse(
      String message, {
        int? week,
        int? day,
      }) async {
    final cleanMessage = message.trim();

    if (cleanMessage.isEmpty) {
      return 'Ве молиме напишете прашање.';
    }

    try {
      if (_apiKey.trim().isEmpty || !_apiKey.startsWith("AIza")) {
        return "API key не е поставен правилно.";
      }

      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
      );

      final context = week != null
          ? 'Корисничката е во $week-та недела${day != null ? ' и $day-ти ден' : ''}.'
          : '';

      final prompt = '''
Ти си љубезен AI асистент за бременост.

Правила:
- Одговарај само на македонски јазик
- Одговорот нека биде јасен, топол и корисен
- Одговорот нека биде 4-6 реда
- Не поставувај медицинска дијагноза
- Ако е сериозен симптом, советувај консултација со лекар

$context

Прашање: $cleanMessage
''';

      final response = await model.generateContent([
        Content.text(prompt),
      ]).timeout(const Duration(seconds: 45));

      final text = response.text?.trim();

      print("GEMINI TEXT: $text");

      if (text == null || text.isEmpty) {
        return "Асистентот моментално не врати одговор. Обидете се повторно.";
      }

      return text;
    } on TimeoutException {
      return "Барањето траеше премногу долго. Проверете интернет и обидете се повторно.";
    } catch (e) {
      print("GEMINI ERROR: $e");
      return "Се појави техничка грешка: $e";
    }
  }
}
