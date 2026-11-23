import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

class PremiumAiGatewayService {
  static final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(region: 'us-central1');

  /// ThÃ«rret Gateway-in Premium AI nÃ« server.
  /// MbÃ«shtet pÃ«rgjigje List ose Map sipas kontratÃ«s sÃ« operacionit.
  static Future<dynamic> invoke({
    required String feature,
    required String operation,
    required String language,
    required Map<String, dynamic> input,
  }) async {
    try {
      final callable = _functions.httpsCallable('premiumAiGateway');
      final response = await callable.call({
        'feature': feature,
        'operation': operation,
        'language': language,
        'input': input,
      });

      final data = response.data;
      if (data == null || !data.containsKey('result')) {
        throw Exception('Serveri nuk ktheu asnjÃ« rezultat AI.');
      }

      return data['result'];
    } on FirebaseFunctionsException catch (e) {
      debugPrint('AI Gateway Error [${e.code}]: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('AI Gateway Unexpected Error: $e');
      rethrow;
    }
  }
}
