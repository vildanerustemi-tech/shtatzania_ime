import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/baby_product.dart';
import '../../domain/repositories/shopping_repository.dart';
import '../models/baby_product_model.dart';
import '../services/ai_shopping_service.dart';

class ShoppingRepositoryImpl implements ShoppingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AIShoppingService _aiService;

  ShoppingRepositoryImpl(this._aiService);

  @override
  Future<BabyProductScan> analyzeProduct({
    required File file,
    required String userId,
    required String language,
    String? manualInfo,
  }) async {
    final String scanId = const Uuid().v4();
    final String storagePath = 'baby_product_scans/$userId/$scanId.jpg';

    // 1. Upload to Storage
    final TaskSnapshot uploadTask = await _storage.ref(storagePath).putFile(file);
    final String imageUrl = await uploadTask.ref.getDownloadURL();

    // 2. AI Analysis
    final analysis = await _aiService.analyzeProduct(
      file: file,
      language: language,
      manualInfo: manualInfo,
    );

    // 3. Save to Firestore
    final scanModel = BabyProductScanModel(
      id: scanId,
      userId: userId,
      imageUrl: imageUrl,
      analysis: analysis,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('baby_product_scans')
        .doc(scanId)
        .set(scanModel.toMap());

    return scanModel;
  }

  @override
  Stream<List<BabyProductScan>> getScanHistory(String userId) {
    return _firestore
        .collection('baby_product_scans')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BabyProductScanModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<void> deleteScan(String scanId) async {
    final doc = await _firestore.collection('baby_product_scans').doc(scanId).get();
    if (doc.exists) {
      final imageUrl = doc.data()?['imageUrl'] as String?;
      if (imageUrl != null) {
        try {
          await _storage.refFromURL(imageUrl).delete();
        } catch (_) {}
      }
    }
    await _firestore.collection('baby_product_scans').doc(scanId).delete();
  }

  @override
  Future<void> toggleFavoriteScan(String scanId, bool isFavorite) async {
    await _firestore
        .collection('baby_product_scans')
        .doc(scanId)
        .update({'isFavorite': isFavorite});
  }

  @override
  Stream<List<ShoppingItem>> getShoppingList(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('baby_shopping_list')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ShoppingItemModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<void> addShoppingItem(ShoppingItem item, String userId) async {
    final model = ShoppingItemModel(
      id: item.id.isEmpty ? const Uuid().v4() : item.id,
      name: item.name,
      category: item.category,
      isPurchased: item.isPurchased,
    );

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('baby_shopping_list')
        .doc(model.id)
        .set(model.toMap());
  }

  @override
  Future<void> updateShoppingItem(ShoppingItem item, String userId) async {
    await addShoppingItem(item, userId);
  }

  @override
  Future<void> deleteShoppingItem(String itemId, String userId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('baby_shopping_list')
        .doc(itemId)
        .delete();
  }
}
