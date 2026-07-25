class PregnancyScan {
  final String id;
  final String userId;
  final String fileUrl;
  final String fileType; // 'image' or 'pdf'
  final int pregnancyWeek;
  final ScanAnalysis analysis;
  final String language;
  final DateTime createdAt;

  PregnancyScan({
    required this.id,
    required this.userId,
    required this.fileUrl,
    required this.fileType,
    required this.pregnancyWeek,
    required this.analysis,
    required this.language,
    required this.createdAt,
  });
}

class ScanAnalysis {
  final String summary;
  final List<String> importantPoints;
  final List<ExplainedValue> explainedValues;
  final List<String> attentionPoints;
  final List<String> doctorQuestions;

  ScanAnalysis({
    required this.summary,
    required this.importantPoints,
    required this.explainedValues,
    required this.attentionPoints,
    required this.doctorQuestions,
  });
}

class ExplainedValue {
  final String name;
  final String value;
  final String explanation;

  ExplainedValue({
    required this.name,
    required this.value,
    required this.explanation,
  });
}
