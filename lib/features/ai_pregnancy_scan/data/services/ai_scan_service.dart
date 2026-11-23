import 'dart:io';
import 'package:shtatzania_ime_new/services/premium_ai_gateway_service.dart';
import 'package:shtatzania_ime_new/services/premium_ai_media.dart';
import 'package:shtatzania_ime_new/services/premium_ai_local_test.dart';
import '../models/pregnancy_scan_model.dart';

class AIScanService {
  Future<ScanAnalysisModel> analyzeDocument({
    required File file,
    required int pregnancyWeek,
    required String language,
    String? userAge,
  }) async {
    final fileBytes = await file.readAsBytes();

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'pregnancyScan',
        operation: 'analyzeDocument',
        language: language,
        input: {
          'media': PremiumAiMedia.prepare(fileBytes),
          'pregnancyWeek': pregnancyWeek,
          'userAge': userAge,
        },
      );
    }

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'pregnancyScan',
        operation: 'analyzeDocument',
        language: language,
        input: {
          'media': PremiumAiMedia.prepare(fileBytes), // Uses same helper for formatting
          'pregnancyWeek': pregnancyWeek,
          'userAge': userAge,
        },
      );

      return ScanAnalysisModel.fromMap(response);
    } catch (e) {
      throw Exception('DÃ«shtoi analiza e dokumentit nga AI: $e');
    }
  }
}
