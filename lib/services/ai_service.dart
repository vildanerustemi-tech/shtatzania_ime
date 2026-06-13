import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

class AIService {
  bool _firstTime = true;

  String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? "";

  GenerativeModel _getModel() {
    // Using gemini-1.5-flash for better stability and compatibility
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
      if (_apiKey.isEmpty) {
        debugPrint("AI ERROR: API Key is missing");
        return 'API Key nuk u gjet. Ju lutem kontrolloni konfigurimin.';
      }
      
      final model = _getModel();
      String context = week != null ? 'Java $week${day != null ? ', dita $day' : ''}.' : '';
      
      // Updated prompt to give the AI context about app features to prevent hallucinations about save/share status
      final prompt = '''
Ti je një asistent profesional i shtatzënisë në aplikacionin "Shtatzania Ime".
Përgjigju në shqip me një ton mbështetës, të ngrohtë dhe informues. Maksimumi 5 fjali. 

Udhëzime mbi funksionalitetet e aplikacionit:
1. Përdoruesit mund të krijojnë certifikata për arritjet e foshnjës në seksionin "Certifikatat e Arritjeve".
2. Certifikatat mund të ruhen në galerinë e telefonit duke përdorur butonin "Ruaj" (ikona download).
3. Certifikatat mund të shpërndahen në platforma si WhatsApp, Instagram Story, etj., duke përdorur butonin "Shpërndaj" ose "Krijo Story Premium".
4. E RËNDËSISHME: Ti nuk ke qasje të drejtpërdrejtë në memorien e telefonit apo në galeri. Nëse përdoruesi pyet nëse një certifikatë u ruajt, udhëzoje të kontrollojë galerinë e fotove në telefonin e tij. Mos thuaj kurrë "certifikata nuk u ruajt" pa pasur informacion real nga sistemi.

$context
Pyetja e përdoruesit: $message
''';

      final response = await model.generateContent([Content.text(prompt)]).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          debugPrint("AI TIMEOUT: Gemini request took too long on ${Platform.isIOS ? 'iOS' : 'Android'}");
          throw Exception("Kërkesa zgjati shumë. Kontrolloni lidhjen tuaj me internetin.");
        },
      );

      final responseText = response.text?.trim();
      if (responseText == null || responseText.isEmpty) {
        debugPrint("AI ERROR: Empty response received from Gemini API");
        return "Më vjen keq, por nuk munda të gjeneroj një përgjigje në këtë moment.";
      }
      return responseText;
    } catch (e) {
      // Detailed logging for iOS debugging as requested
      final os = Platform.isIOS ? 'iOS' : 'Android';
      debugPrint("AI SERVICE ERROR ($os): $e");
      
      if (e is SocketException) {
        return "Problem me rrjetin. Ju lutem kontrolloni internetin.";
      } else if (e is GenerativeAIException) {
        return "Asistenti ka një vështirësi teknike momentale: ${e.message}";
      }
      return "Ndodhi një gabim teknik. Detajet: ${e.toString().split(':').last.trim()}";
    }
  }

  /// Generates a warm, emotional 2-sentence story for Instagram sharing.
  Future<String> generateMilestoneStory(String babyName, String milestoneTitle, {String? extraInfo}) async {
    try {
      if (_apiKey.isEmpty) {
        debugPrint("AI STORY ERROR: API Key missing");
        return "Një moment i paharrueshëm për bebin tim!";
      }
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
      final response = await model.generateContent([Content.text(prompt)]).timeout(
        const Duration(seconds: 15),
      );
      return response.text?.trim() ?? "Sot shënuam një tjetër moment të veçantë me $babyName. Krenare për ty shpirti i mamit!";
    } catch (e) {
      debugPrint("AI STORY GENERATION ERROR: $e");
      return "Sot shënuam një tjetër moment të veçantë me $babyName. Krenare për ty!";
    }
  }

  void resetConversation() => _firstTime = true;
}
