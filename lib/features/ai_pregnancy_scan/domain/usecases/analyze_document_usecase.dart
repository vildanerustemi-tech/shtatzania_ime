import 'dart:io';
import '../entities/pregnancy_scan.dart';
import '../repositories/pregnancy_scan_repository.dart';

class PregnancyScanAnalyzeUseCase {
  final PregnancyScanRepository repository;

  PregnancyScanAnalyzeUseCase(this.repository);

  Future<PregnancyScan> execute({
    required File file,
    required int pregnancyWeek,
    required String language,
    required String userId,
    String? userAge,
  }) {
    return repository.analyzeDocument(
      file: file,
      pregnancyWeek: pregnancyWeek,
      language: language,
      userId: userId,
      userAge: userAge,
    );
  }
}
