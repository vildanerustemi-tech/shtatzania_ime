import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/baby_name.dart';
import '../../domain/repositories/baby_name_repository.dart';
import '../models/baby_name_model.dart';
import '../services/ai_name_service.dart';

class BabyNameRepositoryImpl implements BabyNameRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AINameService _aiNameService;

  BabyNameRepositoryImpl(this._aiNameService);

  @override
  Future<List<BabyName>> generateNames({
    required String gender,
    required String language,
    required String style,
    required String origin,
    required List<String> meanings,
    String? motherPreferences,
    String? fatherPreferences,
  }) async {
    final models = await _aiNameService.generateNames(
      gender: gender,
      language: language,
      style: style,
      origin: origin,
      meanings: meanings,
      motherPreferences: motherPreferences,
      fatherPreferences: fatherPreferences,
    );
    return models;
  }

  @override
  Future<void> saveFavorite(BabyName name, String userId) async {
    final model = BabyNameModel.fromEntity(name);
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('baby_names')
        .doc(name.name) // Using name as ID for simplicity in favorites check
        .set(model.toMap()..['isFavorite'] = true);
  }

  @override
  Future<void> removeFavorite(String nameId, String userId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('baby_names')
        .doc(nameId)
        .delete();
  }

  @override
  Stream<List<BabyName>> getFavorites(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('baby_names')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BabyNameModel.fromMap(doc.data(), doc.id))
            .toList());
  }
}
