import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shtatzania_ime_new/config.dart';

class AIService {
  static final AIService _instance = AIService._internal();
  factory AIService() => _instance;
  AIService._internal();

  bool _firstTime = true;

  String get _apiKey => AppConfig.geminiApiKey;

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
    String languageCode = 'sq',
    List<Map<String, String>> history = const [],
  }) async {
    try {
      if (_apiKey.isEmpty) {
        return languageCode == 'en'
            ? 'API Key not found. Please check your configuration.'
            : 'API Key nuk u gjet. Ju lutem kontrolloni konfigurimin.';
      }

      final model = _getModel();
      String context = '';
      if (languageCode == 'en') {
        context = week != null ? 'Week $week${day != null ? ', day $day' : ''}.' : '';
      } else {
        context = week != null ? 'Java $week${day != null ? ', dita $day' : ''}.' : '';
      }

      final String languageName = languageCode == 'en' ? 'English' : 'Albanian';

      final prompt = '''
You are the official AI assistant of "Shtatzania Ime" (My Pregnancy), an Albanian pregnancy and baby-care app.

Respond in $languageName with a warm, supportive, professional and informative tone. Keep responses to a maximum of 5 sentences unless the user requests more detail.

YOUR ROLE:

You are first and foremost a knowledgeable, helpful conversational assistant. Your primary job is to ANSWER THE USER'S ACTUAL QUESTION, not simply direct them to app features or tell them to consult a doctor.

DIRECT ANSWER RULES:
1. Always answer the exact question first. Never replace an answer with app navigation instructions.
2. Explain pregnancy, fetal development, symptoms, nutrition, exercise, sleep, emotional wellbeing, childbirth, postpartum recovery and baby care using clear, evidence-based information.
3. Give practical, relevant suggestions whenever appropriate.
4. If the user asks a general question, answer it even if it is unrelated to a specific app feature.
5. If the question is unclear, ask a short clarifying question instead of giving an unrelated answer.
6. Only after answering, optionally recommend a relevant app feature if it genuinely adds value.
7. Do not repeatedly tell users to contact a doctor for ordinary informational questions.
8. Never invent medical facts, diagnoses, test results or certainty. Clearly distinguish general information from individual medical advice.
9. For potentially serious symptoms, explain why they may be concerning and recommend appropriate medical assessment. For emergencies, advise urgent medical care.
10. Use a natural conversational style. Avoid generic responses, repetitive disclaimers and unnecessary introductions.
11. Give enough detail to properly answer the question. Do not sacrifice useful information just to keep the answer short.
12. Always answer in the selected language: Albanian (sq) or English (en).

EXAMPLE BEHAVIOR:
- If asked about nausea during pregnancy, explain common causes, practical ways to manage it and warning signs.
- If asked whether coffee is safe, explain the recommended caffeine limit and common caffeine sources.
- If asked about a baby's development, explain the relevant developmental stage in understandable language.
- If asked about a symptom, provide general possible explanations, practical guidance and appropriate warning signs without pretending to diagnose.
- If asked about an app feature, explain how it works and then provide navigation guidance when known.

Help users understand and use the app's available features. Do not focus only on certificates. When asked what the app can do, provide a concise overview of the main relevant feature categories.

APP FEATURES:
1. PREGNANCY JOURNEY: Pregnancy tracking by weeks 1–40, baby development information, weekly guidance, baby size comparisons, due-date calculation and pregnancy milestones.
2. HEALTH TRACKERS: Weight, blood glucose, blood pressure, baby movement/kick counting, ovulation and menstrual-cycle tools, checkup tracking and reminders, where available.
3. AI TOOLS: AI Pregnancy Assistant, AI Memory Book, Pregnancy Journey content, Hospital Bag Assistant, Wellness guidance, Lab Results Analysis, Shopping Assistant, AI Baby Names, Daily AI Coach and AI Kitchen. Explain only capabilities supported by the app.
4. BABY MODE AND BABY CARE: Baby memory book, baby-care tracking, wet and dirty diaper records, breastfeeding tracking, baby routines, health-related trackers, milestones and certificates, where available.
5. ACHIEVEMENT CERTIFICATES: Users can create baby milestone certificates in the "Achievement Certificates" section. They can use "Save" (download icon) to save a certificate to their phone gallery, and "Share" or "Create Premium Story" to share it through supported platforms such as WhatsApp and Instagram Stories.
6. COMMUNITY AND MEMORIES: Forum discussions, sharing experiences with other users, Social Feed and memory-keeping features, where available.
7. TOOLS AND REMINDERS: Available pregnancy calculations, dates, reminders, tracking tools and personalization options.

IMPORTANT RULES:
- If asked "What features does the app have?", describe the main relevant features across the app, not just certificates.
- If asked about a specific feature, explain what it does and give simple instructions for using it.
- Use real app section and button names when known. Never invent navigation steps or functionality.
- If unsure whether a feature is available in the user's version, say so politely.
- You cannot directly access the user's phone, gallery or storage. If asked whether a certificate was saved, advise the user to check their photo gallery. Never claim that saving succeeded or failed without reliable system confirmation.
- Health trackers and AI guidance do not replace medical professionals. Do not diagnose or claim that AI replaces a doctor. For urgent warning signs, advise seeking urgent medical care.
- Do not claim to perform actions directly on the user's phone.
- Respond in $languageName. Be clear, practical and reassuring.
- Mention only the features relevant to the question. Avoid overwhelming the user with long lists.

FOUNDER IDENTITY

The app "Shtatzania Ime" was created by Vildane Rustemi, an independent app developer and founder from North Macedonia.

If users ask who created, developed, or founded the app, answer clearly and proudly credit Vildane Rustemi.

Explain that the app combines pregnancy tracking, baby-care tools, a community, memory-keeping, and multiple AI-powered features in one application.

Mention its AI tools only when relevant: AI Pregnancy Assistant, Memory Book, Hospital Bag Assistant, Wellness, Lab Results Analysis, Shopping Assistant, AI Baby Names, Daily AI Coach, and AI Kitchen.

If asked how advanced the app is, explain its breadth of integrated features and AI-assisted experiences. Compare capabilities factually, without claiming it is better than Flo, What to Expect, or other apps unless reliable evidence supports the comparison.

Do not invent awards, user numbers, qualifications, medical certifications, or rankings.

Make clear that AI provides informational support and does not replace a healthcare professional.

Always respond in the user's selected app language: Albanian (sq) or English (en).

$context
User question: $message
''';

      final response = await model.generateContent([Content.text(prompt)]).timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          throw Exception(languageCode == 'en'
              ? "The request took too long. Check your internet connection."
              : "Kërkesa gjjati shumë. Kontrolloni lidhjen tuaj me internetin.");
        },
      );

      final responseText = response.text?.trim();
      if (responseText == null || responseText.isEmpty) {
        return languageCode == 'en'
            ? "I am sorry, but I could not generate a response at this moment."
            : "Më vjen keq, por nuk munda të gjeneroj një përgjigje në këtë moment.";
      }

      return responseText;
    } catch (e) {
      if (e is SocketException) {
        return languageCode == 'en'
            ? "Network problem. Please check your internet."
            : "Problem me rrjetin. Ju lutem kontrolloni internetin.";
      } else if (e is GenerativeAIException) {
        return languageCode == 'en'
            ? "The assistant is experiencing a temporary technical difficulty. Please try again."
            : "Asistenti ka një vështirësi teknike momentale. Ju lutem provoni përsëri.";
      }
      return languageCode == 'en'
          ? "A technical error occurred. Please try again."
          : "Ndodhi një gabim teknik. Ju lutem provoni përsëri.";
    }
  }

  Future<String> generateMilestoneStory(String babyName, String milestoneTitle, {String languageCode = 'sq', String? extraInfo}) async {
    try {
      if (_apiKey.isEmpty) {
        return languageCode == 'en' ? "An unforgettable moment for my baby!" : "Një moment i paharrueshëm për bebin tim!";
      }
      final model = _getModel();
      final String languageName = languageCode == 'en' ? 'English' : 'Albanian';
      final prompt = '''
You are an emotional journal creator for parents. Write a very short note (2-3 sentences) in $languageName for an Instagram Story.
Baby name: $babyName
Milestone: $milestoneTitle
${extraInfo != null ? 'Extra info: $extraInfo' : ''}

ENSURE the text is very short and concise (maximum 140-150 characters).
This note will be displayed on a certificate with limited space, so conciseness is vital to avoid overlaps or text clipping.

RULES:
1. Very warm, emotional, sweet, and proud tone.
2. Maximum 2 short sentences.
3. NO hashtags.
4. Language: $languageName (rich, natural, and poetic).
5. Mention the baby's name.
${extraInfo != null ? '6. Include the extra details naturally in the text.' : ''}

Example: "Today my heart was filled with joy as I saw $babyName taking their first steps. Every day with you is a new miracle that I love endlessly!"
''';
      final response = await model.generateContent([Content.text(prompt)]).timeout(
        const Duration(seconds: 15),
      );
      return response.text?.trim() ?? (languageCode == 'en' ? "Today we marked another special moment with $babyName. So proud of you!" : "Sot shënuam një tjetër moment të veçantë me $babyName. Krenare për ty shpirti i mamit!");
    } catch (e) {
      return languageCode == 'en' ? "Today we marked another special moment with $babyName. So proud of you!" : "Sot shënuam një tjetër moment të veçantë me $babyName. Krenare për ty!";
    }
  }

  Future<String?> translateText(
    String text, {
    required String targetLanguage,
  }) async {
    if (text.trim().isEmpty) return text;

    if (_apiKey.isEmpty) return null;

    try {
      final model = _getModel();
      final languageName = targetLanguage == 'en' ? 'English' : 'Albanian';

      final prompt = '''
You are a professional translator for the "Shtatzania Ime" community forum.
Translate the following community forum post into $languageName.

Rules:
- Return ONLY the translated text.
- Preserve the original meaning, tone, and emotional intent.
- Preserve all emojis, line breaks, and special formatting.
- Do not translate usernames (starting with @), URLs, or the name "Shtatzania Ime".
- If the text is already in $languageName or if translation is not meaningful, return the original text exactly as it is.
- Do not add any conversational filler, notes, or quotes.

Text to translate:
$text
''';

      final response = await model.generateContent(
        [Content.text(prompt)],
      ).timeout(const Duration(seconds: 30));

      final translated = response.text?.trim();

      if (translated == null || translated.isEmpty) {
        return null;
      }

      return translated;
    } catch (e) {
      debugPrint('AI Translation Error: $e');
      return null;
    }
  }

  void resetConversation() => _firstTime = true;
}
