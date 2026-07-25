import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../config.dart';
import '../models/nutrition_profile_model.dart';

class AINutritionService {
  final String _apiKey = AppConfig.geminiApiKey;

  Future<Map<String, dynamic>> getDailyPlan({
    required NutritionProfileModel profile,
    required String language,
  }) async {
    final model = GenerativeModel(
      model: 'gemini-flash-latest',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.7,
      ),
    );

    final prompt = _buildPlanPrompt(profile, language);

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text;
      if (text == null) throw Exception('AI plan generation failed');
      return jsonDecode(text);
    } catch (e) {
      throw Exception('Error generating AI nutrition plan: $e');
    }
  }

  Future<String> analyzeFood({
    required File image,
    required String language,
    int? week,
  }) async {
    final model = GenerativeModel(
      model: 'gemini-flash-latest',
      apiKey: _apiKey,
    );

    final bytes = await image.readAsBytes();
    final prompt = _buildScanPrompt(language, week);

    final content = [
      Content.multi([
        TextPart(prompt),
        DataPart('image/jpeg', bytes),
      ])
    ];

    try {
      final response = await model.generateContent(content);
      return response.text ?? 'Nuk u gjet asnjë informacion.';
    } catch (e) {
      throw Exception('Error analyzing food image: $e');
    }
  }

  Future<Map<String, dynamic>> generateRecipe({
    required List<String> ingredients,
    required NutritionProfileModel profile,
    required String language,
  }) async {
    final model = GenerativeModel(
      model: 'gemini-flash-latest',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.7,
      ),
    );

    final prompt = _buildRecipePrompt(ingredients, profile, language);

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text;
      if (text == null) throw Exception('AI recipe generation failed');
      return jsonDecode(text);
    } catch (e) {
      throw Exception('Error generating AI recipe: $e');
    }
  }

  String _buildPlanPrompt(NutritionProfileModel profile, String language) {
    String stage = profile.pregnancyWeek != null 
        ? "shtatzënë në javën e ${profile.pregnancyWeek}" 
        : "pas lindjes (bebi ${profile.babyAgeMonths} muajsh)";
    
    return '''
Ti je një AI Nutrition Coach profesional i specializuar për shtatzëni dhe periudhën pas lindjes.
Gjenero një plan ushqimor ditor për një nënë që është $stage.
Detajet e nënës:
- Pesha: ${profile.weight}kg, Gjatësia: ${profile.height}cm
- Aktiviteti: ${profile.activityLevel}
- Preferencat: ${profile.preferences.join(', ')}
- Alergjitë: ${profile.allergies.join(', ')}
- Kufizimet: ${profile.restrictions.join(', ')}

KËRKESAT:
1. Propozo Mëngjes, Drekë, Darkë dhe Snaks.
2. Jep këshilla për hidratim.
3. Trego pse këto ushqime janë të rëndësishme për këtë fazë.

PËRGJIGJU VETËM NË FORMATIN JSON në gjuhën ${language == 'sq' ? 'Shqipe' : 'English'}.

STRUKTURA:
{
  "dailyPlan": "Përmbledhje e shkurtër e planit",
  "meals": [
    {
      "type": "Mëngjesi",
      "name": "Titulli i vaktit",
      "description": "Shpjegimi i vlerave",
      "ingredients": ["përbërësi 1", "përbërësi 2"]
    }
  ],
  "snacks": ["snack 1", "snack 2"],
  "hydrationTips": ["këshillë 1", "këshillë 2"]
}
''';
  }

  String _buildRecipePrompt(
      List<String> ingredients,
      NutritionProfileModel profile,
      String language,
      ) {
    return '''
Krijo një recetë të shëndetshme për një nënë ${profile.pregnancyWeek != null ? 'shtatzënë në javën ${profile.pregnancyWeek}' : 'pas lindjes'}.

Përdor këta përbërës:
${ingredients.join(', ')}

PËRGJIGJU VETËM JSON valid në gjuhën ${language == 'sq' ? 'Shqipe' : 'English'}.

Struktura:
{
  "title": "Emri i recetës",
  "preparationTime": "Koha e përgatitjes",
  "ingredients": ["përbërësi 1", "përbërësi 2"],
  "steps": ["hapi 1", "hapi 2"],
  "nutritionBenefits": "Shpjego vlerat ushqyese shkurt"
}

Mos përdor markdown si ```json.
Mos shto tekst jashtë JSON.
''';
  }
  String _buildScanPrompt(String language, int? week) {
    return '''
Analizo këtë imazh të ushqimit.

Identifiko ushqimin dhe jep informacion nutricional të përgjithshëm.

${week != null ? 'Përdoruesja është në javën $week të shtatzënisë. Jep informacion nëse ushqimi është i përshtatshëm në këtë fazë.' : ''}

Përgjigju shkurt dhe qartë në gjuhën ${language == 'sq' ? 'Shqipe' : 'English'}.

Mos jep diagnoza mjekësore.
Mos zëvendëso këshillën e mjekut.
''';
  }
}
