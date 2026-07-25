import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/pregnancy_scan.dart';
import '../../domain/usecases/analyze_document_usecase.dart';
import '../../domain/usecases/get_scan_history_usecase.dart';

class AIScanController extends ChangeNotifier {
  final PregnancyScanAnalyzeUseCase analyzeDocumentUseCase;
  final PregnancyScanGetHistoryUseCase getScanHistoryUseCase;

  AIScanController({
    required this.analyzeDocumentUseCase,
    required this.getScanHistoryUseCase,
  });

  bool _isAnalyzing = false;
  bool get isAnalyzing => _isAnalyzing;

  String? _error;
  String? get error => _error;

  List<PregnancyScan> _history = [];
  List<PregnancyScan> get history => _history;

  Future<PregnancyScan?> scanDocument({
    required File file,
    required int pregnancyWeek,
    required String userId,
    required String language,
    String? userAge,
  }) async {
    _isAnalyzing = true;
    _error = null;
    notifyListeners();

    try {
      final result = await analyzeDocumentUseCase.execute(
        file: file,
        pregnancyWeek: pregnancyWeek,
        language: language,
        userId: userId,
        userAge: userAge,
      );
      return result;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  void loadHistory(String userId) {
    getScanHistoryUseCase.execute(userId).listen((scans) {
      _history = scans;
      notifyListeners();
    });
  }
}
