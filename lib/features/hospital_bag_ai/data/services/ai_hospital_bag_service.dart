import 'dart:convert';
import 'package:shtatzania_ime_new/services/premium_ai_gateway_service.dart';
import 'package:shtatzania_ime_new/services/premium_ai_local_test.dart';
import '../models/hospital_bag_model.dart';

class AIHospitalBagService {
  Future<List<HospitalBagCategoryModel>> generateChecklist({
    required int pregnancyWeek,
    required String deliveryType,
    required String season,
    required String babyGender,
    required String hospitalStay,
    required String language,
  }) async {
    // 1. Check for local preflight test (debug only)
    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'hospitalBag',
        operation: 'generateChecklist',
        language: language,
        input: {
          'pregnancyWeek': pregnancyWeek,
          'deliveryType': deliveryType,
          'season': season,
          'babyGender': babyGender,
          'hospitalStay': hospitalStay,
        },
      );
    }

    // 2. Production: Invoke server-side AI Gateway
    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'hospitalBag',
        operation: 'generateChecklist',
        language: language,
        input: {
          'pregnancyWeek': pregnancyWeek,
          'deliveryType': deliveryType,
          'season': season,
          'babyGender': babyGender,
          'hospitalStay': hospitalStay,
        },
      );

      final List<dynamic> categoriesJson = response['categories'] ?? [];
      return categoriesJson
          .map((cat) => HospitalBagCategoryModel.fromMap(cat))
          .toList();
    } catch (e) {
      throw Exception('Dështoi gjenerimi i listës nga AI: $e');
    }
  }
}
