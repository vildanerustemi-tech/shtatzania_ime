import 'package:shtatzania_ime_new/services/premium_ai_gateway_service.dart';
import 'package:shtatzania_ime_new/services/premium_ai_local_test.dart';
import '../models/pregnancy_memory_model.dart';

class AIJourneyService {
  Future<Map<String, dynamic>> generateJourneyStory({
    required List<PregnancyMemoryModel> memories,
    required String language,
    String? userName,
  }) async {
    final input = {
      'memories': memories.map((m) => {
        'pregnancyWeek': m.pregnancyWeek,
        'type': m.type.name,
        'description': m.description,
      }).toList(),
      'userName': userName,
    };

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'pregnancyJourney',
        operation: 'generateJourneyStory',
        language: language,
        input: input,
      );
    }

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'pregnancyJourney',
        operation: 'generateJourneyStory',
        language: language,
        input: input,
      );

      return Map<String, dynamic>.from(response);
    } catch (e) {
      throw Exception('Dështoi gjenerimi i historisë së udhëtimit nga AI: $e');
    }
  }
}
