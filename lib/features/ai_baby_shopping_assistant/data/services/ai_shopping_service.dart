import 'dart:io';
import 'package:shtatzania_ime_new/services/premium_ai_gateway_service.dart';
import 'package:shtatzania_ime_new/services/premium_ai_media.dart';
import 'package:shtatzania_ime_new/services/premium_ai_local_test.dart';
import '../models/baby_product_model.dart';

class AIShoppingService {
  Future<ProductAnalysisModel> analyzeProduct({
    required File file,
    required String language,
    String? manualInfo,
  }) async {
    final bytes = await file.readAsBytes();
    final input = {
      'media': PremiumAiMedia.prepare(bytes),
      'manualInfo': manualInfo,
    };

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'babyShopping',
        operation: 'analyzeProduct',
        language: language,
        input: input,
      );
    }

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'babyShopping',
        operation: 'analyzeProduct',
        language: language,
        input: input,
      );

      return ProductAnalysisModel.fromMap(response);
    } catch (e) {
      throw Exception('DÃ«shtoi analiza e produktit nga AI: $e');
    }
  }
}
