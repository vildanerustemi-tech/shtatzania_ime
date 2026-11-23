import 'package:shtatzania_ime_new/services/premium_ai_gateway_service.dart';
import 'package:shtatzania_ime_new/services/premium_ai_local_test.dart';
import '../models/mood_entry_model.dart';

class MoodService {
  Future<String> getAIEmotionalSupport({
    required List<MoodEntryModel> history,
    required String currentNotes,
    required int pregnancyWeek,
    required String language,
  }) async {
    final input = {
      'history': history.take(5).map((e) => {
        'mood': e.mood.name,
        'notes': e.notes,
      }).toList(),
      'currentNotes': currentNotes,
      'pregnancyWeek': pregnancyWeek,
    };

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'moodTracker',
        operation: 'getAIEmotionalSupport',
        language: language,
        input: input,
      );
    }

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'moodTracker',
        operation: 'getAIEmotionalSupport',
        language: language,
        input: input,
      );

      // Backend returns {"supportMessage": "...", "reflectionQuestion": "...", "selfCareActivity": "...", "safetyNote": "..."}
      // The current UI expects a single string response. We combine them or return the message.
      final message = response['supportMessage'] ?? '';
      final question = response['reflectionQuestion'] ?? '';
      final activity = response['selfCareActivity'] ?? '';

      return '$message\n\n$question\n\n$activity';
    } catch (e) {
      throw Exception('Dështoi mbështetja emocionale nga AI: $e');
    }
  }
}
