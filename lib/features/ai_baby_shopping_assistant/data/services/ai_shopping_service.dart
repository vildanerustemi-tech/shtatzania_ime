import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../config.dart';
import '../models/baby_product_model.dart';

class AIShoppingService {
  final String _apiKey = AppConfig.geminiApiKey;

  Future<ProductAnalysisModel> analyzeProduct({
    required File file,
    required String language,
    String? manualInfo,
  }) async {
    final model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.1,
      ),
    );

    final fileBytes = await file.readAsBytes();
    final prompt = _buildPrompt(language, manualInfo);

    final content = [
      Content.multi([
        TextPart(prompt),
        DataPart('image/jpeg', fileBytes),
      ])
    ];

    try {
      final response = await model.generateContent(content);
      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        throw Exception('AI analysis failed to return a response');
      }

      final Map<String, dynamic> jsonMap = jsonDecode(responseText);
      return ProductAnalysisModel.fromMap(jsonMap);
    } catch (e) {
      throw Exception('Error during product AI analysis: $e');
    }
  }

  String _buildPrompt(String language, String? manualInfo) {
    String langName = language == 'sq' ? 'Albanian' : 'English';

    return '''
You are a professional baby product expert and safety consultant. 
Analyze this baby product from the image provided.
${manualInfo != null ? 'Additional info: $manualInfo' : ''}

CRITICAL REQUIREMENTS:
1. Identify the product name, category, and recommended age.
2. Provide a safety rating based on ingredients or general usage: 'safe' (🟢 Good choice), 'cautious' (🟡 Check details), or 'attention' (🔴 Needs attention).
3. Summarize the product's benefits and quality.
4. List positive points.
5. List things to check or potential concerns (e.g., specific chemicals in lotions, small parts in toys).
6. Provide 3 specific questions parents should ask their pediatrician about this product.

RULES:
- DO NOT claim the product is medically approved or certified.
- Provide general educational guidance ONLY.
- If the image is not a baby product, indicate so in the summary.

PËRGJIGJU VETËM NË FORMATIN JSON në gjuhën $langName.

JSON STRUCTURE:
{
  "productName": "Name of the product",
  "category": "Food/Cosmetic/Toy/etc",
  "recommendedAge": "0-6 months, 1 year+, etc",
  "rating": "safe/cautious/attention",
  "summary": "Educational summary...",
  "positivePoints": ["Point 1", "Point 2"],
  "thingsToCheck": ["Concern 1", "Concern 2"],
  "doctorQuestions": ["Question 1", "Question 2"]
}
''';
  }
}
