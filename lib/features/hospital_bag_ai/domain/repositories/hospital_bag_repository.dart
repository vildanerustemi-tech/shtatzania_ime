import '../entities/hospital_bag_item.dart';

abstract class HospitalBagRepository {
  Future<HospitalBagChecklist> generateChecklist({
    required int pregnancyWeek,
    required String deliveryType,
    required String season,
    required String babyGender,
    required String hospitalStay,
    required String language,
  });

  Future<void> updateChecklist(HospitalBagChecklist checklist);
  
  Stream<HospitalBagChecklist?> getChecklist(String userId);

  Future<void> saveChecklist(HospitalBagChecklist checklist);
}
