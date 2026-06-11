import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class AIService {
  bool _firstTime = true;

  String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? "";

  GenerativeModel _getModel() {
    return GenerativeModel(
      model: 'gemini-2.5-flash',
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
    try {
      if (_apiKey.isEmpty) return 'API Key nuk u gjet.';
      final model = _getModel();
      String context = week != null ? 'Java $week${day != null ? ', dita $day' : ''}.' : '';
      final prompt = '''
Ti je një përgjegjës profesional për shtatzëninë në aplikacionin "Shtatzania Ime".
Përgjigju në shqip, ton mbështetës, maksimumi 5 fjali. 
$context
Pyetja: $message
''';
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text?.trim() ?? "Nuk munda të gjeneroj një përgjigje.";
    } catch (e) {
      return "Ndodhi një gabim teknik.";
    }
  }

  /// Generates a warm, emotional 2-sentence story for Instagram sharing.
  Future<String> generateMilestoneStory(String babyName, String milestoneTitle, {String? extraInfo}) async {
    try {
      if (_apiKey.isEmpty) return "Një moment i paharrueshëm për bebin tim!";
      final model = _getModel();
      final prompt = '''
Ti je një krijues ditarësh emocionalë për prindërit. Shkruaj një shënim shumë të shkurtër (2-3 fjali) në gjuhën shqipe për një Instagram Story.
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
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text?.trim() ?? "Sot shënuam një tjetër moment të veçantë me $babyName. Krenare për ty shpirti i mamit!";
    } catch (e) {
      return "Sot shënuam një tjetër moment të veçantë me $babyName. Krenare për ty!";
    }
  }

  void resetConversation() => _firstTime = true;
}
