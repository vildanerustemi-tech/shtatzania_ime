import '../entities/pregnancy_scan.dart';
import '../repositories/pregnancy_scan_repository.dart';

class PregnancyScanGetHistoryUseCase {
  final PregnancyScanRepository repository;

  PregnancyScanGetHistoryUseCase(this.repository);

  Stream<List<PregnancyScan>> execute(String userId) {
    return repository.getScanHistory(userId);
  }
}
