import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../config.dart';
import '../models/pregnancy_scan_model.dart';

class AIScanService {
  final String _apiKey = AppConfig.geminiApiKey;

  Future<ScanAnalysisModel> analyzeDocument({
    required File file,
    required int pregnancyWeek,
    required String language,
    String? userAge,
  }) async {
    final model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.1,
      ),
    );

    final fileBytes = await file.readAsBytes();
    final extension = file.path.split('.').last.toLowerCase();
    final mimeType = extension == 'pdf' ? 'application/pdf' : 'image/jpeg';

    final prompt = _buildPrompt(pregnancyWeek, language, userAge);

    final content = [
      Content.multi([
        TextPart(prompt),
        DataPart(mimeType, fileBytes),
      ])
    ];

    try {
      final response = await model.generateContent(content);
      final responseText = response.text;
      
      if (responseText == null || responseText.isEmpty) {
        throw Exception('AI analysis failed to return a response');
      }

      final Map<String, dynamic> jsonMap = jsonDecode(responseText);
      return ScanAnalysisModel.fromMap(jsonMap);
    } catch (e) {
      throw Exception('Error during AI analysis: $e');
    }
  }

  String _buildPrompt(int week, String language, String? age) {
    return '''
Ti je një asistent mjekësor AI i specializuar në shëndetin e shtatzënisë dhe interpretimin e dokumenteve mjekësore.
Detyra jote është të analizosh këtë dokument (analiza gjaku, urine ose eko) për një nënë në javën e $week të shtatzënisë.
Mosha e nënës: ${age ?? 'Nuk specifikohet'}.

KËRKESAT E ANALIZËS:
1. Identifiko parametrat kryesorë (psh Hemoglobina, HCG, Glukoza, etj).
2. Shpjegoni çdo parametër në gjuhë të thjeshtë dhe të kuptueshme ("Explained Values").
3. Krahaso vlerat me ato normale për javën e $week të shtatzënisë.
4. Krijo një përmbledhje të qartë ("Summary").
5. Identifiko pikat që kërkojnë vëmendje ("Attention Points").
6. Sugjero 3-5 pyetje specifike që nëna duhet t'i bëjë mjekut të saj bazuar në këtë raport ("Doctor Questions").

RREGULLA KRITIKE:
- MOS jep diagnoza mjekësore përfundimtare.
- MOS sugjero ilaçe ose trajtime specifike.
- GJITHMONË shto një shënim që ky raport duhet të diskutohet me mjekun.
- Nëse imazhi nuk është një raport mjekësor, thuaj që nuk mund ta analizosh këtë lloj dokumenti.

PËRGJIGJU VETËM NË FORMATIN JSON në gjuhën ${language == 'sq' ? 'Shqipe' : 'English'}.

STRUKTURA E JSON:
{
  "summary": "Përmbledhje e raportit...",
  "importantPoints": ["Pika 1", "Pika 2"],
  "explainedValues": [
    {
      "name": "Emri i parametrit",
      "value": "Vlera",
      "explanation": "Shpjegimi i thjeshtë..."
    }
  ],
  "attentionPoints": ["Çfarë duhet parë me kujdes..."],
  "doctorQuestions": ["Pyetje 1", "Pyetje 2"]
}
''';
  }
}
