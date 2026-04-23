import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  final apiKey = dotenv.env['GEMINI_API_KEY'];
  static const String _apiKey = 'AIzaSyD7c84rylfeFdXE4lrZWSkVZSfen_pAigw';
  static bool firstTime = true;
  Future<String> getResponse(
      String message, {
        int? week,
        int? day,
        List<Map<String, String>> history = const [],
      }) async {
    try {
      final cleanMessage = message.trim();
      if (cleanMessage.isEmpty) {
        return 'Ju lutem shkruani një pyetje.';
      }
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
- Jep përgjigje të mesme (jo shumë të gjata, jo shumë të shkurtra)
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
- Jep përgjigje të mesme (jo shumë të gjata, jo shumë të shkurtra)
- Mos bëj shumë pyetje në fund
- Jep këshilla praktike
- Mos jep diagnozë mjekësore

$context

Pyetja: $cleanMessage
''';

      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-pro:generateContent?key=$_apiKey',
      );

      final body = {
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ]
      };

      final response = await http
          .post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "role": "user",
              "parts": [
                {"text": prompt}
              ]
            }
          ]
        }),
      )
      .timeout(const Duration(seconds: 60));

      print('GEMINI STATUS: ${response.statusCode}');
      print('GEMINI BODY: ${response.body}');

      if (response.statusCode != 200) {
        return 'Ndodhi një gabim teknik. Ju lutem provoni përsëri.';
      }

      final data = jsonDecode(response.body);

      final text = data['candidates']?[0]?['content']?['parts']?[0]?['text']
          ?.toString()
          .trim();

      if (text == null || text.isEmpty) {
        return 'Nuk mora përgjigje nga asistenti.';
      }

      return text;
    } on TimeoutException {
      return 'Kërkesa zgjati shumë. Kontrolloni internetin dhe provoni përsëri.';
    } catch (e, st) {
      print('GEMINI ERROR: $e');
      print(st);
      return 'Ndodhi një gabim teknik. Ju lutem provoni përsëri.';
    }
  }
}