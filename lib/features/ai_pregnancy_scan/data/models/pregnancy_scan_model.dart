import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/pregnancy_scan.dart';

class PregnancyScanModel extends PregnancyScan {
  PregnancyScanModel({
    required super.id,
    required super.userId,
    required super.fileUrl,
    required super.fileType,
    required super.pregnancyWeek,
    required super.analysis,
    required super.language,
    required super.createdAt,
  });

  factory PregnancyScanModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PregnancyScanModel(
      id: doc.id,
      userId: data['userId'],
      fileUrl: data['fileUrl'],
      fileType: data['fileType'],
      pregnancyWeek: data['pregnancyWeek'],
      language: data['language'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      analysis: ScanAnalysisModel.fromMap(data['analysis']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'fileUrl': fileUrl,
      'fileType': fileType,
      'pregnancyWeek': pregnancyWeek,
      'language': language,
      'createdAt': Timestamp.fromDate(createdAt),
      'analysis': (analysis as ScanAnalysisModel).toMap(),
    };
  }
}

class ScanAnalysisModel extends ScanAnalysis {
  ScanAnalysisModel({
    required super.summary,
    required super.importantPoints,
    required super.explainedValues,
    required super.attentionPoints,
    required super.doctorQuestions,
  });

  factory ScanAnalysisModel.fromMap(Map<String, dynamic> map) {
    return ScanAnalysisModel(
      summary: map['summary'] ?? '',
      importantPoints: List<String>.from(map['importantPoints'] ?? []),
      attentionPoints: List<String>.from(map['attentionPoints'] ?? []),
      doctorQuestions: List<String>.from(map['doctorQuestions'] ?? []),
      explainedValues: (map['explainedValues'] as List? ?? [])
          .map((v) => ExplainedValueModel.fromMap(v))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'summary': summary,
      'importantPoints': importantPoints,
      'explainedValues': explainedValues
          .map((v) => (v as ExplainedValueModel).toMap())
          .toList(),
      'attentionPoints': attentionPoints,
      'doctorQuestions': doctorQuestions,
    };
  }
}

class ExplainedValueModel extends ExplainedValue {
  ExplainedValueModel({
    required super.name,
    required super.value,
    required super.explanation,
  });

  factory ExplainedValueModel.fromMap(Map<String, dynamic> map) {
    return ExplainedValueModel(
      name: map['name'] ?? '',
      value: map['value'] ?? '',
      explanation: map['explanation'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'value': value,
      'explanation': explanation,
    };
  }
}
