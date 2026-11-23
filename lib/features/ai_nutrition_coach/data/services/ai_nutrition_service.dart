import 'dart:io';
import 'package:shtatzania_ime_new/services/premium_ai_gateway_service.dart';
import 'package:shtatzania_ime_new/services/premium_ai_media.dart';
import 'package:shtatzania_ime_new/services/premium_ai_local_test.dart';
import '../models/nutrition_profile_model.dart';

class AINutritionService {
  Future<Map<String, dynamic>> getDailyPlan({
    required NutritionProfileModel profile,
    required String language,
  }) async {
    final input = {'profile': profile.toMap()};

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'nutritionCoach',
        operation: 'getDailyPlan',
        language: language,
        input: input,
      );
    }

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'nutritionCoach',
        operation: 'getDailyPlan',
        language: language,
        input: input,
      );
      return Map<String, dynamic>.from(response);
    } catch (e) {
      throw Exception('DÃ«shtoi gjenerimi i planit ushqimor nga AI: $e');
    }
  }

  Future<String> analyzeFood({
    required File image,
    required String language,
    required NutritionProfileModel? profile,
    int? week,
  }) async {
    final bytes = await image.readAsBytes();
    final input = {
      'media': PremiumAiMedia.prepare(bytes),
      'week': week,
      'profile': profile?.toMap(),
    };

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'nutritionCoach',
        operation: 'analyzeFood',
        language: language,
        input: input,
      );
    }

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'nutritionCoach',
        operation: 'analyzeFood',
        language: language,
        input: input,
      );
      return response['advice'] ?? response['nutritionalValue'] ?? '';
    } catch (e) {
      throw Exception('DÃ«shtoi analiza e ushqimit nga AI: $e');
    }
  }

  Future<Map<String, dynamic>> generateRecipe({
    required List<String> ingredients,
    required NutritionProfileModel profile,
    required String language,
  }) async {
    final input = {'ingredients': ingredients, 'profile': profile.toMap()};

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'nutritionCoach',
        operation: 'generateRecipe',
        language: language,
        input: input,
      );
    }

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'nutritionCoach',
        operation: 'generateRecipe',
        language: language,
        input: input,
      );
      return Map<String, dynamic>.from(response);
    } catch (e) {
      throw Exception('DÃ«shtoi gjenerimi i recetÃ«s nga AI: $e');
    }
  }
}
