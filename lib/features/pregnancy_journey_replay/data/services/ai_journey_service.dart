import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../config.dart';
import '../models/pregnancy_memory_model.dart';

class AIJourneyService {
  final String _apiKey = AppConfig.geminiApiKey;

  Future<Map<String, dynamic>> generateJourneyStory({
    required List<PregnancyMemoryModel> memories,
    required String language,
    String? userName,
  }) async {
    final model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.8,
      ),
    );

    final String memoriesPrompt = memories.map((m) {
      return 'Week ${m.pregnancyWeek}: ${m.type.name} - ${m.description}';
    }).join('\n');

    final prompt = _buildPrompt(memoriesPrompt, language, userName);

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        throw Exception('AI failed to generate journey story');
      }

      return jsonDecode(responseText);
    } catch (e) {
      throw Exception('Error during AI story generation: $e');
    }
  }

  String _buildPrompt(String memories, String language, String? name) {
    String langName = language == 'sq' ? 'Albanian' : (language == 'mk' ? 'Macedonian' : 'English');
    
    return '''
Ti je një shkrimtar tregimesh emocionalë dhe asistent i shtatzënisë.
Detyra jote është të transformosh kujtimet e shtatzënisë së një nëne në një histori të bukur dhe prekëse.
Emri i nënës: ${name ?? 'Nënë'}.

KUJTIMET E GRUMBULLUARA:
$memories

KËRKESAT:
1. Krijo një histori tregimtare, emocionale dhe mbështetëse që përmbledh rrugëtimin nga fillimi deri tani.
2. Identifiko momentet më emocionale ("Emotional Moments").
3. Krijo pikat kryesore javore ("Weekly Highlights").
4. Krijo tituj të shkurtër (captions) për videot ose albumet e kujtimeve.

PËRGJIGJU VETËM NË FORMATIN JSON në gjuhën $langName.

STRUKTURA E JSON:
{
  "title": "Titulli i rrugëtimit tuaj (psh Mrekullia e Jetës)",
  "story": "Historia e plotë emocionale...",
  "weeklyHighlights": ["Java 12: Takimi i parë me ty në eko", "Java 20: Lëvizja jote e parë"],
  "emotionalMoments": ["Pika 1", "Pika 2"],
  "captions": ["Caption 1", "Caption 2"]
}
''';
  }
}
