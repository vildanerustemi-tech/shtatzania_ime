import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../config.dart';
import '../models/baby_name_model.dart';

class AINameService {
  final String _apiKey = AppConfig.geminiApiKey;

  Future<List<BabyNameModel>> generateNames({
    required String gender,
    required String language,
    required String style,
    required String origin,
    required List<String> meanings,
    String? motherPreferences,
    String? fatherPreferences,
  }) async {
    final model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.8,
      ),
    );

    final prompt = _buildPrompt(
      gender: gender,
      language: language,
      style: style,
      origin: origin,
      meanings: meanings,
      motherPrefs: motherPreferences,
      fatherPrefs: fatherPreferences,
    );

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        throw Exception('AI failed to generate names');
      }

      final List<dynamic> jsonList = jsonDecode(responseText);
      return jsonList.map((item) => BabyNameModel.fromMap(item, '')).toList();
    } catch (e) {
      throw Exception('Error generating baby names: $e');
    }
  }

  String _buildPrompt({
    required String gender,
    required String language,
    required String style,
    required String origin,
    required List<String> meanings,
    String? motherPrefs,
    String? fatherPrefs,
  }) {
    String langName = language == 'sq' ? 'Albanian' : (language == 'mk' ? 'Macedonian' : 'English');
    
    return '''
You are a professional baby name consultant AI. 
Generate 10 high-quality baby names based on these criteria:
- Gender: $gender
- Language: $langName
- Style: $style
- Origin: $origin
- Themes/Meanings: ${meanings.join(', ')}
${motherPrefs != null ? '- Mother\'s favorites: $motherPrefs' : ''}
${fatherPrefs != null ? '- Father\'s favorites: $fatherPrefs' : ''}

For each name, provide:
1. name: The name itself.
2. meaning: A beautiful and detailed explanation of what the name means in $langName.
3. origin: The cultural or linguistic origin.
4. pronunciation: How to pronounce it.
5. popularity: General popularity status (e.g., Rare, Trendy, Classic).
6. why_choose_this_name: A short, persuasive sentence on why parents should choose this name.

Return the response ONLY as a valid JSON array of objects.
The response must be in $langName language.

Example item structure:
{
  "name": "Arber",
  "meaning": "Përfaqëson emrin e vjetër të shqiptarëve...",
  "origin": "Shqiptar",
  "pronunciation": "Ar-ber",
  "popularity": "Klasik",
  "why_choose_this_name": "Një emër me histori të pasur..."
}
''';
  }
}
