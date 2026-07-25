import 'dart:io';
import '../entities/pregnancy_scan.dart';

abstract class PregnancyScanRepository {
  Future<PregnancyScan> analyzeDocument({
    required File file,
    required int pregnancyWeek,
    required String language,
    required String userId,
    String? userAge,
  });

  Stream<List<PregnancyScan>> getScanHistory(String userId);

  Future<void> deleteScan(String scanId);
}
