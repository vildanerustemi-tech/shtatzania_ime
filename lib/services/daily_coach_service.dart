import 'package:shtatzania_ime_new/services/premium_ai_gateway_service.dart';
import 'package:shtatzania_ime_new/services/premium_ai_local_test.dart';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/models/daily_coach_model.dart';

class DailyCoachService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  Future<DailyCoachAdvice?> getTodayAdvice(
    int week, {
    String languageCode = 'sq',
  }) async {
    if (PremiumAiLocalTest.enabled) {
      return await generateDailyAdvice(week, languageCode: languageCode);
    }

    if (_uid.isEmpty) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (_uid.isEmpty) return _getFallbackAdvice(week, languageCode: languageCode);
    }

    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    try {
      final snapshot = await _db
          .collection('daily_ai_coach')
          .where('userId', isEqualTo: _uid)
          .where('languageCode', isEqualTo: languageCode)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return DailyCoachAdvice.fromFirestore(snapshot.docs.first);
      }

      return await generateDailyAdvice(week, languageCode: languageCode);
    } catch (e) {
      return await generateDailyAdvice(week, languageCode: languageCode);
    }
  }

  Future<DailyCoachAdvice?> generateDailyAdvice(
    int week, {
    String languageCode = 'sq',
  }) async {
    final input = {'week': week};

    if (PremiumAiLocalTest.enabled) {
      return await PremiumAiLocalTest.request(
        feature: 'dailyCoach',
        operation: 'generateDailyAdvice',
        language: languageCode,
        input: input,
      );
    }

    if (_uid.isEmpty) return _getFallbackAdvice(week, languageCode: languageCode);

    try {
      final response = await PremiumAiGatewayService.invoke(
        feature: 'dailyCoach',
        operation: 'generateDailyAdvice',
        language: languageCode,
        input: input,
      );

      final advice = DailyCoachAdvice(
        id: '',
        userId: _uid,
        languageCode: languageCode,
        date: DateTime.now(),
        pregnancyWeek: week,
        babyDevelopment: response['babyDevelopment'] ?? '',
        motherTip: response['motherTip'] ?? '',
        foodRecommendation: response['foodRecommendation'] ?? '',
        activityAdvice: response['activityAdvice'] ?? '',
        motivationalMessage: response['motivationalMessage'] ?? '',
        isFavorite: false,
        createdAt: DateTime.now(),
      );

      final docRef = await _db.collection('daily_ai_coach').add(advice.toMap());
      return advice.copyWith(id: docRef.id);
    } catch (e) {
      return _getFallbackAdvice(week, languageCode: languageCode);
    }
  }

  DailyCoachAdvice _getFallbackAdvice(int week, {String languageCode = 'sq'}) {
    final isEn = languageCode == 'en';
    return DailyCoachAdvice(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      userId: _uid,
      languageCode: languageCode,
      date: DateTime.now(),
      pregnancyWeek: week,
      babyDevelopment: isEn ? 'Your baby is growing beautifully this week!' : 'Bebi juaj po rritet mrekullueshëm këtë javë!',
      motherTip: isEn ? 'Stay hydrated and take short rests.' : 'Qëndroni të hidratuara dhe bëni pushime të shkurtra.',
      foodRecommendation: isEn ? 'Try adding more leafy greens to your diet.' : 'Provoni të shtoni më shumë perime jeshile në dietën tuaj.',
      activityAdvice: isEn ? 'A gentle 15-minute walk is great for circulation.' : 'Një ecje e lehtë 15-minutëshe është e shkëlqyer për qarkullimin.',
      motivationalMessage: isEn ? 'You are doing an amazing job, Mama!' : 'Po bëni një punë të mahnitshme, Mami!',
      isFavorite: false,
      createdAt: DateTime.now(),
    );
  }

  Future<List<DailyCoachAdvice>> getAdviceHistory() async {
    if (_uid.isEmpty) return [];
    try {
      final snapshot = await _db
          .collection('daily_ai_coach')
          .where('userId', isEqualTo: _uid)
          .orderBy('date', descending: true)
          .limit(20)
          .get();
      return snapshot.docs.map((doc) => DailyCoachAdvice.fromFirestore(doc)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> toggleFavorite(String adviceId, bool isFavorite) async {
    if (adviceId.isEmpty || adviceId.startsWith('temp_')) return;
    try {
      await _db.collection('daily_ai_coach').doc(adviceId).update({'isFavorite': isFavorite});
    } catch (e) {}
  }
}
