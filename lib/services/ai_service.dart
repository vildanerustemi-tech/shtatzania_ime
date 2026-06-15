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
    
    // Diagnostic logging requested by user
    debugPrint("GEMINI KEY LENGTH: ${_apiKey.length}");
    debugPrint("GEMINI KEY PRESENT: ${_apiKey.isNotEmpty}");

    try {
      if (_apiKey.isEmpty) {
        debugPrint("AI ERROR ($os): API Key is missing from dart-define");
        return 'API Key nuk u gjet. Ju lutem kontrolloni konfigurimin.';
      }
      
      debugPrint("AI INFO ($os): Sending request to Gemini (model: gemini-1.5-flash)");
      
      final model = _getModel();
      String context = week != null ? 'Java $week${day != null ? ', dita $day' : ''}.' : '';
      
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
          debugPrint("AI TIMEOUT ($os): Gemini request timed out after 15s");
          throw Exception("Kërkesa zgjati shumë. Kontrolloni lidhjen tuaj me internetin.");
        },
      );

      final responseText = response.text?.trim();
      if (responseText == null || responseText.isEmpty) {
        debugPrint("AI ERROR ($os): Received null or empty text from Gemini");
        if (response.candidates.isNotEmpty) {
           debugPrint("AI DEBUG ($os): Finish reason: ${response.candidates.first.finishReason}");
           debugPrint("AI DEBUG ($os): Safety ratings: ${response.candidates.first.safetyRatings}");
        }
        return "Më vjen keq, por nuk munda të gjeneroj një përgjigje në këtë moment.";
      }
      
      debugPrint("AI SUCCESS ($os): Received response (${responseText.length} chars)");
      return responseText;
    } catch (e, stackTrace) {
      debugPrint("AI SERVICE EXCEPTION ($os): $e");
      debugPrint("AI STACK TRACE ($os): $stackTrace");
      
      if (e is SocketException) {
        return "Problem me rrjetin. Ju lutem kontrolloni internetin.";
      } else if (e is GenerativeAIException) {
        debugPrint("AI DETAILED ERROR ($os): ${e.message}");
        return "Asistenti ka një vështirësi teknike momentale: ${e.message}";
      }
      return "Ndodhi një gabim teknik. Ju lutem provoni përsëri.";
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
