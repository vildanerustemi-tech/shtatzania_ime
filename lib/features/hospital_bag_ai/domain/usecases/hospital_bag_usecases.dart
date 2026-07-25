import '../entities/hospital_bag_item.dart';
import '../repositories/hospital_bag_repository.dart';

class GenerateHospitalBagUseCase {
  final HospitalBagRepository repository;
  GenerateHospitalBagUseCase(this.repository);

  Future<HospitalBagChecklist> execute({
    required int pregnancyWeek,
    required String deliveryType,
    required String season,
    required String babyGender,
    required String hospitalStay,
    required String language,
  }) {
    return repository.generateChecklist(
      pregnancyWeek: pregnancyWeek,
      deliveryType: deliveryType,
      season: season,
      babyGender: babyGender,
      hospitalStay: hospitalStay,
      language: language,
    );
  }
}

class GetHospitalBagUseCase {
  final HospitalBagRepository repository;
  GetHospitalBagUseCase(this.repository);

  Stream<HospitalBagChecklist?> execute(String userId) {
    return repository.getChecklist(userId);
  }
}

class UpdateHospitalBagUseCase {
  final HospitalBagRepository repository;
  UpdateHospitalBagUseCase(this.repository);

  Future<void> execute(HospitalBagChecklist checklist) {
    return repository.updateChecklist(checklist);
  }
}

class SaveHospitalBagUseCase {
  final HospitalBagRepository repository;
  SaveHospitalBagUseCase(this.repository);

  Future<void> execute(HospitalBagChecklist checklist) {
    return repository.saveChecklist(checklist);
  }
}
