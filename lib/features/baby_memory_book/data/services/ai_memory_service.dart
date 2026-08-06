import 'dart:convert';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../config.dart';

class AIMemoryService {
  final String _apiKey = AppConfig.geminiApiKey;

  GenerativeModel _getModel({bool isFlash = true}) {
    return GenerativeModel(
      model: isFlash ? 'gemini-2.5-flash' : 'gemini-2.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
      ),
    );
  }

  Future<String> analyzeMemoryPhoto({
    required List<int> imageBytes,
    required String mimeType,
    required String language,
  }) async {
    final model = _getModel(isFlash: true);

    String langName = language == 'sq' ? 'Albanian' : (language == 'mk'
        ? 'Macedonian'
        : 'English');

    final prompt = '''
Ti je një asistent emocional për krijimin e kujtimeve të bebit.
Analizo këtë fotografi dhe krijo një kujtim të bukur, prekës dhe poetik.

E RËNDËSISHME:
- Kthe vetëm tekstin final të kujtimit.
- Mos kthe JSON.
- Mos përdor {} ose [].
- Mos shto fusha si title, description, text ose content.
- Mos përdor markdown.
- Mos shto shpjegime.

Shkruaj vetëm një paragraf emocional në gjuhën $langName.
''';

    try {
      final response = await model.generateContent([
        Content.multi([
          TextPart(prompt),
          DataPart(mimeType, Uint8List.fromList(imageBytes)),
        ])
      ]).timeout(const Duration(seconds: 20));

      final text = response.text;
      if (text == null || text.isEmpty) throw Exception('AI photo analysis failed');

      return text.trim();
    } catch (e) {
      throw Exception('Error analyzing memory photo: $e');
    }
  }

  Future<String> generateMemoryContent({
    required String input,
    required String language,
  }) async {
    final model = _getModel(isFlash: true);

    String langName = language == 'sq'
        ? 'Albanian'
        : (language == 'mk' ? 'Macedonian' : 'English');

    final prompt = '''
Ti je një asistent emocional për krijimin e kujtimeve të bebit.
Bazuar në përshkrimin e prindit, krijo një kujtim të bukur, prekës dhe poetik.

Përshkrimi:
"$input"

E RËNDËSISHME:
- Kthe vetëm tekstin final të kujtimit.
- Mos kthe JSON.
- Mos përdor {} ose [].
- Mos shto fusha si title, description, text ose content.
- Mos përdor markdown.
- Mos shto shpjegime.

Shkruaj vetëm një paragraf emocional në gjuhën $langName.
''';

    try {
      final response = await model.generateContent([
        Content.text(prompt)
      ]).timeout(const Duration(seconds: 15));

      final text = response.text;

      if (text == null || text.isEmpty) {
        throw Exception('AI content generation failed');
      }

      return text.trim();
    } catch (e) {
      throw Exception('Error generating AI memory: $e');
    }
  }

  Future<String> generateStory({
    required List<Map<String, dynamic>> memories,
    required String language,
  }) async {
    final model = _getModel(isFlash: true);

    String langName = language == 'sq' ? 'Albanian' : (language == 'mk' ? 'Macedonian' : 'English');

    final String memoriesText = memories.map((m) => "- ${m['title']}: ${m['description']}").join('\n');

    final prompt = '''
You are a professional storyteller for baby memory books. 
Create a cohesive, beautiful, and emotional story based on these baby memories:
$memoriesText

The story should flow naturally from pregnancy to the current stage, highlighting the growth and the love.
Language: $langName.

Return ONLY the plain text of the story. Do NOT use JSON or structured formatting.
''';

    try {
      final response = await model.generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 25));
      return response.text?.trim() ?? '';
    } catch (e) {
      throw Exception('Error generating story: $e');
    }
  }
}
