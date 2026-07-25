import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../config.dart';
import '../models/hospital_bag_model.dart';

class AIHospitalBagService {
  final String _apiKey = AppConfig.geminiApiKey;

  Future<List<HospitalBagCategoryModel>> generateChecklist({
    required int pregnancyWeek,
    required String deliveryType,
    required String season,
    required String babyGender,
    required String hospitalStay,
    required String language,
  }) async {
    final model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.7,
      ),
    );

    final prompt = _buildPrompt(
      pregnancyWeek: pregnancyWeek,
      deliveryType: deliveryType,
      season: season,
      babyGender: babyGender,
      hospitalStay: hospitalStay,
      language: language,
    );

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        throw Exception('AI failed to generate checklist');
      }

      final Map<String, dynamic> jsonMap = jsonDecode(responseText);
      final List<dynamic> categoriesJson = jsonMap['categories'] ?? [];

      return categoriesJson.map((cat) => HospitalBagCategoryModel.fromMap(cat)).toList();
    } catch (e) {
      throw Exception('Error generating hospital bag checklist: $e');
    }
  }

  String _buildPrompt({
    required int pregnancyWeek,
    required String deliveryType,
    required String season,
    required String babyGender,
    required String hospitalStay,
    required String language,
  }) {
    String langName = language == 'sq' ? 'Albanian' : (language == 'mk' ? 'Macedonian' : 'English');

    return '''
You are a professional maternity assistant. 
Generate a comprehensive hospital bag checklist for an expecting mother.

Context:
- Current pregnancy week: $pregnancyWeek
- Delivery type: $deliveryType
- Season: $season
- Baby gender: $babyGender
- Planned hospital stay: $hospitalStay

Instructions:
- Provide items for: Mother, Baby, Partner, and Essential Documents.
- Tailor the items based on the season ($season) and delivery type ($deliveryType).
- Use simple and clear language.
- For each item, include a short helpful description.
- Assign a priority: 'high', 'medium', or 'low'.

Return the response ONLY as a valid JSON object.
The response must be in $langName language.

JSON Structure:
{
  "categories": [
    {
      "title": "Category Title (e.g., Mother's Bag)",
      "items": [
        {
          "name": "Item Name",
          "description": "Why it is needed",
          "priority": "high/medium/low",
          "completed": false
        }
      ]
    }
  ]
}
''';
  }
}
