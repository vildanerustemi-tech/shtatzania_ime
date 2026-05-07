import 'package:google_generative_ai/google_generative_ai.dart';

class AISafety {
  static List<SafetySetting> get safetySettings => [
        SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium),
        SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium),
        SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.medium),
        SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.medium),
      ];

  static bool containsUrgentSymptoms(String message) {
    final urgentSymptoms = [
    'крварење', 'крв', 'силна болка', 'болка во стомакот', 'не се движи',
    'бебето не се движи', 'истекување на течност', 'пукна водењакот', 'бебето не се движи',
    'висока температура', 'отежнато дишење', 'се онесвестува', 'губење на свест'];
    
    final lowerMessage = message.toLowerCase();
    return urgentSymptoms.any((symptom) => lowerMessage.contains(symptom));
  }
}
