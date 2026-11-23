import 'package:shtatzania_ime_new/services/premium_ai_gateway_service.dart';
import 'package:shtatzania_ime_new/services/premium_ai_media.dart';
import 'package:shtatzania_ime_new/services/premium_ai_local_test.dart';

class AIMemoryService {
  Future<String> analyzeMemoryPhoto({
    required List<int> imageBytes,
    required String mimeType,
    required String language,
  }) async {
    final input = {'media': PremiumAiMedia.prepare(imageBytes)};

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'memoryBook',
        operation: 'analyzeMemoryPhoto',
        language: language,
        input: input,
      );
    }

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'memoryBook',
        operation: 'analyzeMemoryPhoto',
        language: language,
        input: input,
      );
      return response['memoryText'] ?? '';
    } catch (e) {
      throw Exception('DÃ«shtoi analiza e fotos nga AI: $e');
    }
  }

  Future<String> generateMemoryContent({
    required String input,
    required String language,
  }) async {
    final inputData = {'description': input};

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'memoryBook',
        operation: 'generateMemoryContent',
        language: language,
        input: inputData,
      );
    }

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'memoryBook',
        operation: 'generateMemoryContent',
        language: language,
        input: inputData,
      );
      return response['memoryText'] ?? '';
    } catch (e) {
      throw Exception('DÃ«shtoi gjenerimi i kujtimit nga AI: $e');
    }
  }

  Future<String> generateStory({
    required List<Map<String, dynamic>> memories,
    required String language,
  }) async {
    final input = {
      'memories': memories.map((m) => {
        'title': m['title']?.toString() ?? '',
        'description': m['description']?.toString() ?? '',
      }).toList(),
    };

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'memoryBook',
        operation: 'generateStory',
        language: language,
        input: input,
      );
    }

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'memoryBook',
        operation: 'generateStory',
        language: language,
        input: input,
      );
      return response['story'] ?? '';
    } catch (e) {
      throw Exception('DÃ«shtoi gjenerimi i historisÃ« nga AI: $e');
    }
  }
}
