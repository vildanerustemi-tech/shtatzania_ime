import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/baby_product.dart';
import '../../domain/usecases/shopping_usecases.dart';

class ShoppingController extends ChangeNotifier {
  final ShoppingAnalyzeProductUseCase analyzeProductUseCase;
  final ShoppingGetScanHistoryUseCase getScanHistoryUseCase;
  final ShoppingToggleFavoriteScanUseCase toggleFavoriteScanUseCase;
  final ShoppingGetListUseCase getShoppingListUseCase;
  final ShoppingAddItemUseCase addShoppingItemUseCase;
  final ShoppingUpdateItemUseCase updateShoppingItemUseCase;
  final ShoppingDeleteItemUseCase deleteShoppingItemUseCase;

  ShoppingController({
    required this.analyzeProductUseCase,
    required this.getScanHistoryUseCase,
    required this.toggleFavoriteScanUseCase,
    required this.getShoppingListUseCase,
    required this.addShoppingItemUseCase,
    required this.updateShoppingItemUseCase,
    required this.deleteShoppingItemUseCase,
  });

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  String? _error;
  String? get error => _error;

  List<BabyProductScan> _scanHistory = [];
  List<BabyProductScan> get scanHistory => _scanHistory;

  List<ShoppingItem> _shoppingList = [];
  List<ShoppingItem> get shoppingList => _shoppingList;

  void loadData(String userId) {
    getScanHistoryUseCase.execute(userId).listen((scans) {
      _scanHistory = scans;
      notifyListeners();
    });

    getShoppingListUseCase.execute(userId).listen((items) {
      _shoppingList = items;
      notifyListeners();
    });
  }

  Future<BabyProductScan?> analyzeProduct({
    required File file,
    required String userId,
    required String language,
    String? manualInfo,
  }) async {
    _isBusy = true;
    _error = null;
    notifyListeners();

    try {
      final result = await analyzeProductUseCase.execute(
        file: file,
        userId: userId,
        language: language,
        manualInfo: manualInfo,
      );
      return result;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String scanId, bool isFavorite) async {
    try {
      await toggleFavoriteScanUseCase.execute(scanId, isFavorite);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addShoppingItem(String name, String category, String userId) async {
    final item = ShoppingItem(id: '', name: name, category: category);
    await addShoppingItemUseCase.execute(item, userId);
  }

  Future<void> togglePurchased(ShoppingItem item, String userId) async {
    final updated = item.copyWith(isPurchased: !item.isPurchased);
    await updateShoppingItemUseCase.execute(updated, userId);
  }

  Future<void> deleteItem(String itemId, String userId) async {
    await deleteShoppingItemUseCase.execute(itemId, userId);
  }
}
