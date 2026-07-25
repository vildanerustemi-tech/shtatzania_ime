import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../config.dart';
import '../models/mood_entry_model.dart';

class MoodService {
  final String _apiKey = AppConfig.geminiApiKey;

  Future<String> getAIEmotionalSupport({
    required List<MoodEntryModel> history,
    required String currentNotes,
    required int pregnancyWeek,
    required String language,
  }) async {
    final model = GenerativeModel(
      model: 'gemini-flash-latest',
      apiKey: _apiKey,
    );

    final historyText = history.take(5).map((e) => 'Mood: ${e.mood.name}, Notes: ${e.notes}').join('\n');
    final prompt = _buildPrompt(historyText, currentNotes, pregnancyWeek, language);

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text;
      if (text == null || text.isEmpty) {
        throw Exception('AI failed to generate emotional support');
      }
      return text;
    } catch (e) {
      throw Exception('Error during AI mood analysis: $e');
    }
  }

  String _buildPrompt(String history, String notes, int week, String language) {
    String langName = language == 'sq' ? 'Albanian' : (language == 'mk' ? 'Macedonian' : 'English');

    return '''
You are a compassionate and empathetic emotional wellness assistant for pregnant and postpartum mothers.
The mother is currently in week $week of her journey.

RECENT HISTORY:
$history

CURRENT NOTES:
"$notes"

YOUR GOAL:
1. Provide gentle, supportive, and non-judgmental emotional guidance.
2. Offer a reflection question to help her process her feelings.
3. Suggest one small, actionable self-care activity.
4. Keep the tone warm, positive, and validating.

IMPORTANT SAFETY RULES:
- DO NOT provide medical or psychological diagnoses (e.g., do not say "You have PPD").
- If the notes indicate severe distress, thoughts of self-harm, or extreme anxiety, add a clear but gentle recommendation to contact a healthcare professional or a trusted person immediately.
- This is general wellness support, not therapy.

Please respond in $langName.
''';
  }
}
