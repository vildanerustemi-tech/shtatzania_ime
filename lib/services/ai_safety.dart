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
      'gjakderdhje', 'gjak', 'dhimbje e forte', 'dhimbje barku', 'nuk leviz', 
      'nuk po leviz bebja', 'humbje lëngu', 'u derdh uji', 'fëmija nuk lëviz', 
      'temperaturë e lartë', 'frymëmarrje e vështirë', 'te fiket', 'humbje ndjenjash'
    ];
    
    final lowerMessage = message.toLowerCase();
    return urgentSymptoms.any((symptom) => lowerMessage.contains(symptom));
  }
}
