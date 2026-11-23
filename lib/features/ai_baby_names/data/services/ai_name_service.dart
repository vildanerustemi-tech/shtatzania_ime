import 'package:shtatzania_ime_new/services/premium_ai_gateway_service.dart';
import 'package:shtatzania_ime_new/services/premium_ai_local_test.dart';
import '../models/baby_name_model.dart';

class AINameService {
  Future<List<BabyNameModel>> generateNames({
    required String gender,
    required String language,
    required String style,
    required String origin,
    required List<String> meanings,
    String? motherPreferences,
    String? fatherPreferences,
  }) async {
    final input = {
      'gender': gender,
      'style': style,
      'origin': origin,
      'meanings': meanings,
      'motherPreferences': motherPreferences,
      'fatherPreferences': fatherPreferences,
    };

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'babyNames',
        operation: 'generateNames',
        language: language,
        input: input,
      );
    }

    try {
      final List<dynamic> response = await PremiumAiGatewayService.invoke(
        feature: 'babyNames',
        operation: 'generateNames',
        language: language,
        input: input,
      );

      return response.map((item) => BabyNameModel.fromMap(item, '')).toList();
    } catch (e) {
      throw Exception('Dështoi gjenerimi i emrave nga AI: $e');
    }
  }
}
