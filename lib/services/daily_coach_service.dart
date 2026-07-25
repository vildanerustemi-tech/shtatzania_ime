import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shtatzania_ime_new/config.dart';
import 'package:shtatzania_ime_new/models/daily_coach_model.dart';

class DailyCoachService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  GenerativeModel _getModel() {
    return GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: AppConfig.geminiApiKey,
      generationConfig: GenerationConfig(
        temperature: 0.2, // Lower temperature for more stable JSON
        topP: 0.95,
        topK: 40,
        maxOutputTokens: 1024,
        responseMimeType: 'application/json',
      ),
    );
  }

  Future<DailyCoachAdvice?> getTodayAdvice(int week) async {
    // Ensure we have a user before proceeding
    if (_uid.isEmpty) {
      // Small delay and retry once in case auth is just initializing
      await Future.delayed(const Duration(milliseconds: 500));
      if (_uid.isEmpty) return _getFallbackAdvice(week);
    }

    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    try {
      final snapshot = await _db
          .collection('daily_ai_coach')
          .where('userId', isEqualTo: _uid)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return DailyCoachAdvice.fromFirestore(snapshot.docs.first);
      }

      return await generateDailyAdvice(week);
    } catch (e) {
      print('DailyCoachService getTodayAdvice Error: $e');
      // If Firestore fails (e.g. index issue), still try to generate advice to show user
      return await generateDailyAdvice(week);
    }
  }

  Future<DailyCoachAdvice?> generateDailyAdvice(int week) async {
    if (_uid.isEmpty) return _getFallbackAdvice(week);

    final model = _getModel();

    final prompt = '''
Ti je "Daily AI Coach" për aplikacionin "Shtatzania Ime".
Krijo një këshillë ditore për një grua shtatzënë në javën $week.

KËRKOJMË VETËM JSON VALID.
Mos shkruaj asnjë tekst para ose pas JSON.
Mos përdor markdown.

Formati i detyrueshëm JSON:
{
  "babyDevelopment": "Zhvillimi i bebit këtë javë...",
  "motherTip": "Këshillë për mamin...",
  "foodRecommendation": "Rekomandim ushqimor...",
  "activityAdvice": "Këshillë për aktivitet...",
  "motivationalMessage": "Mesazh motivues..."
}

RREGULLA TË RREPTA:
- Përgjigju vetëm në gjuhën shqipe.
- PËRDOR vetëm thonjëza teke (') nëse duhet të citosh diçka brenda vlerave, kurrë thonjëza dyshe (").
- Mos përdor rreshta të rinj (newline) brenda vlerave të stringjeve.
- Max 150 karaktere për fushë.
''';

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      String? text = response.text;
      
      if (text == null || text.isEmpty) {
        print('DailyCoachService: AI response was empty');
        return _getFallbackAdvice(week);
      }

      // Clean the response from AI
      text = _cleanJsonResponse(text);

      Map<String, dynamic> data = {};
      bool parsingSuccess = false;

      try {
        data = jsonDecode(text);
        parsingSuccess = true;
      } catch (e) {
        print('DailyCoachService JSON Parsing Error: $e. Content: $text');
        data = _parseJsonWithRegex(text);
        if (data.isNotEmpty) parsingSuccess = true;
      }
      
      final advice = DailyCoachAdvice(
        id: '',
        userId: _uid,
        date: DateTime.now(),
        pregnancyWeek: week,
        babyDevelopment: data['babyDevelopment'] ?? 'Bebi juaj po vazhdon zhvillimin e tij të mrekullueshëm këtë javë.',
        motherTip: data['motherTip'] ?? 'Dëgjoni nevojat e trupit tuaj dhe bëni pushime të shpeshta.',
        foodRecommendation: data['foodRecommendation'] ?? 'Sigurohuni të merrni vitaminat e nevojshme dhe pini shumë ujë.',
        activityAdvice: data['activityAdvice'] ?? 'Një shëtitje e shkurtër mund të ndihmojë në rritjen e energjisë suaj.',
        motivationalMessage: data['motivationalMessage'] ?? 'Çdo ditë që kalon ju afron më shumë me bebin tuaj. Jeni e fortë!',
        isFavorite: false,
        createdAt: DateTime.now(),
      );

      // Save to Firestore only if we had some success parsing or we want to cache the fallback
      try {
        final docRef = await _db.collection('daily_ai_coach').add(advice.toMap());
        return advice.copyWith(id: docRef.id);
      } catch (e) {
        print('DailyCoachService: Failed to save to Firestore: $e');
        return advice; // Return the advice anyway even if save failed
      }
    } catch (e) {
      print('DailyCoachService generateDailyAdvice Final Catch: $e');
      return _getFallbackAdvice(week);
    }
  }

  String _cleanJsonResponse(String text) {
    text = text.trim();
    
    // 1. Remove Markdown code blocks if AI ignored instructions
    if (text.contains('```')) {
      final regExp = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```');
      final match = regExp.firstMatch(text);
      if (match != null) {
        text = match.group(1) ?? text;
      } else {
        text = text.replaceAll('```json', '').replaceAll('```', '');
      }
    }
    
    // 2. Isolate JSON object (find first { and last })
    int firstBrace = text.indexOf('{');
    int lastBrace = text.lastIndexOf('}');
    if (firstBrace != -1 && lastBrace != -1 && lastBrace > firstBrace) {
      text = text.substring(firstBrace, lastBrace + 1);
    }

    // 3. Replace actual newlines/tabs with spaces to prevent Unterminated String error
    // but keep escaped ones if they exist (though we asked not to)
    text = text.replaceAll('\n', ' ').replaceAll('\r', ' ').replaceAll('\t', ' ');

    return text.trim();
  }

  Map<String, dynamic> _parseJsonWithRegex(String text) {
    final Map<String, dynamic> result = {};
    final fields = [
      'babyDevelopment',
      'motherTip',
      'foodRecommendation',
      'activityAdvice',
      'motivationalMessage'
    ];

    for (var field in fields) {
      // More robust regex to handle escaped quotes or slightly messy JSON
      final regex = RegExp('"$field"\\s*:\\s*"(.*?)(?<!\\\\)"', dotAll: true);
      final match = regex.firstMatch(text);
      if (match != null) {
        String value = match.group(1) ?? '';
        // Unescape some basic things
        value = value.replaceAll('\\"', '"').replaceAll('\\n', '\n').trim();
        result[field] = value;
      }
    }
    return result;
  }

  DailyCoachAdvice _getFallbackAdvice(int week) {
    return DailyCoachAdvice(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      userId: _uid,
      date: DateTime.now(),
      pregnancyWeek: week,
      babyDevelopment: 'Bebi juaj po vazhdon zhvillimin e tij të mrekullueshëm këtë javë.',
      motherTip: 'Dëgjoni nevojat e trupit tuaj dhe bëni pushime të shpeshta.',
      foodRecommendation: 'Sigurohuni të merrni vitaminat e nevojshme dhe pini shumë ujë.',
      activityAdvice: 'Një shëtitje e shkurtër mund të ndihmojë në rritjen e energjisë suaj.',
      motivationalMessage: 'Çdo ditë që kalon ju afron më shumë me bebin tuaj. Jeni e fortë!',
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
      print('Error getting history: $e');
      return [];
    }
  }

  Future<void> toggleFavorite(String adviceId, bool isFavorite) async {
    if (adviceId.isEmpty || adviceId.startsWith('temp_')) return;
    try {
      await _db.collection('daily_ai_coach').doc(adviceId).update({'isFavorite': isFavorite});
    } catch (e) {
      print('Error toggling favorite: $e');
    }
  }
}
