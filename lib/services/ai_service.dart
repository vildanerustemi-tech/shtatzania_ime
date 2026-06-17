import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:shtatzania_ime_new/config.dart';

class AIService {
  bool _firstTime = true;

  String get _apiKey => AppConfig.geminiApiKey;

  GenerativeModel _getModel() {
    return GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
      safetySettings: [
        SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium),
        SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium),
        SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.medium),
        SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.medium),
      ],
      generationConfig: GenerationConfig(
        temperature: 0.8,
        topP: 0.95,
        topK: 40,
        maxOutputTokens: 2048,
      ),
    );
  }

  Future<String> getResponse(
    String message, {
    int? week,
    int? day,
    List<Map<String, String>> history = const [],
  }) async {
    final os = Platform.isIOS ? 'iOS' : 'Android';
    
    debugPrint("=== AI DEBUG START ===");
    debugPrint("Platform: $os");
    debugPrint("API Key Length: ${_apiKey.length}");
    debugPrint("API Key Empty: ${_apiKey.isEmpty}");
    debugPrint("=== AI DEBUG END ===");

    if (_apiKey.isEmpty) {
      return "DEBUG: API_KEY_EMPTY";
    } else {
      return "DEBUG: API_KEY_FOUND_${_apiKey.length}";
    }
  }

  Future<String> generateMilestoneStory(String babyName, String milestoneTitle, {String? extraInfo}) async {
    final os = Platform.isIOS ? 'iOS' : 'Android';

    // Diagnostic logging requested by user
    debugPrint("GEMINI STORY KEY LENGTH: ${_apiKey.length}");
    debugPrint("GEMINI STORY KEY PRESENT: ${_apiKey.isNotEmpty}");

    try {
      if (_apiKey.isEmpty) {
        debugPrint("AI STORY ERROR ($os): API Key missing");
        return "Një moment i paharrueshëm për bebin tim!";
      }
      final model = _getModel();
      final prompt = '''
Ti je një krijues ditarësh emocionalë për prindërit. Shkruaj një shënim shumë të shkurtër (2-3 fjali) in Albanian for an Instagram Story.
Bebi quhet: $babyName
Arritja: $milestoneTitle
${extraInfo != null ? 'Detaje shtesë: $extraInfo' : ''}

SIGUROHU që teksti të jetë shumë i shkurtër dhe konciz (maksimumi 140-150 karaktere).
Ky shënim do të shfaqet në një certifikatë me hapësirë të kufizuar, prandaj konciziteti është jetik për të shmangur mbivendosjet apo prerjen e tekstit.

RREGULLAT:
1. Ton shumë i ngrohtë, emocional, i ëmbël dhe krenar.
2. Maksimumi 2 fjali të shkurtra.
3. PA hashtags.
4. Gjuha: Shqip e pasur, natyrale dhe poetike.
5. Përmend emrin e bebit.
${extraInfo != null ? '6. Përfshi detajet shtesë në mënyrë natyrale në tekst.' : ''}

Shembull: "Sot zemra ime u mbush plot kur pashë $babyName duke bërë hapat e parë. Çdo ditë me ty është një mrekulli e re që e dua pafund!"
''';
      final response = await model.generateContent([Content.text(prompt)]).timeout(
        const Duration(seconds: 15),
      );
      return response.text?.trim() ?? "Sot shënuam një tjetër moment të veçantë me $babyName. Krenare për ty shpirti i mamit!";
    } catch (e) {
      debugPrint("AI STORY GENERATION ERROR ($os): $e");
      return "Sot shënuam një tjetër moment të veçantë me $babyName. Krenare për ty!";
    }
  }

  void resetConversation() => _firstTime = true;
}
