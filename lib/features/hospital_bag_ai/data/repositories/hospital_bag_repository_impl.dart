import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/features/hospital_bag_ai/data/models/hospital_bag_model.dart';
import '../../domain/entities/hospital_bag_item.dart';
import '../../domain/repositories/hospital_bag_repository.dart';
import '../services/ai_hospital_bag_service.dart';

class HospitalBagRepositoryImpl implements HospitalBagRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AIHospitalBagService _aiService;

  HospitalBagRepositoryImpl(this._aiService);

  @override
  Future<HospitalBagChecklist> generateChecklist({
    required int pregnancyWeek,
    required String deliveryType,
    required String season,
    required String babyGender,
    required String hospitalStay,
    required String language,
  }) async {
    final categories = await _aiService.generateChecklist(
      pregnancyWeek: pregnancyWeek,
      deliveryType: deliveryType,
      season: season,
      babyGender: babyGender,
      hospitalStay: hospitalStay,
      language: language,
    );

    return HospitalBagChecklist(
      id: '', // Will be set on save
      userId: '', // Will be set on save
      categories: categories,
      progress: 0.0,
      createdAt: DateTime.now(),
      deliveryType: deliveryType,
      season: season,
    );
  }

  @override
  Future<void> saveChecklist(HospitalBagChecklist checklist) async {
    // Convert entities to maps manually to avoid casting issues
    final List<Map<String, dynamic>> categoriesData = checklist.categories.map((cat) {
      return {
        'title': cat.title,
        'items': cat.items.map((item) {
          return {
            'name': item.name,
            'description': item.description,
            'priority': item.priority,
            'isCompleted': item.isCompleted,
          };
        }).toList(),
      };
    }).toList();

    final Map<String, dynamic> data = {
      'userId': checklist.userId,
      'categories': categoriesData,
      'progress': checklist.progress,
      'createdAt': Timestamp.fromDate(checklist.createdAt),
      'deliveryType': checklist.deliveryType,
      'season': checklist.season,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('hospital_bag_checklists')
        .doc(checklist.userId)
        .set(data);
  }

  @override
  Future<void> updateChecklist(HospitalBagChecklist checklist) async {
    await saveChecklist(checklist);
  }

  @override
  Stream<HospitalBagChecklist?> getChecklist(String userId) {
    return _firestore
        .collection('hospital_bag_checklists')
        .doc(userId)
        .snapshots()
        .map((doc) {
          if (!doc.exists) return null;
          return HospitalBagChecklistModel.fromFirestore(doc);
        });
  }
}
