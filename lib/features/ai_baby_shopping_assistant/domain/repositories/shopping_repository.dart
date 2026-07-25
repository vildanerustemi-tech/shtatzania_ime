import 'dart:io';
import '../entities/baby_product.dart';

abstract class ShoppingRepository {
  Future<BabyProductScan> analyzeProduct({
    required File file,
    required String userId,
    required String language,
    String? manualInfo,
  });

  Stream<List<BabyProductScan>> getScanHistory(String userId);
  Future<void> deleteScan(String scanId);
  Future<void> toggleFavoriteScan(String scanId, bool isFavorite);

  Stream<List<ShoppingItem>> getShoppingList(String userId);
  Future<void> addShoppingItem(ShoppingItem item, String userId);
  Future<void> updateShoppingItem(ShoppingItem item, String userId);
  Future<void> deleteShoppingItem(String itemId, String userId);
}
