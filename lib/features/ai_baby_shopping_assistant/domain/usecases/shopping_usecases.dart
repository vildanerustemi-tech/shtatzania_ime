import 'dart:io';
import '../entities/baby_product.dart';
import '../repositories/shopping_repository.dart';

class ShoppingAnalyzeProductUseCase {
  final ShoppingRepository repository;
  ShoppingAnalyzeProductUseCase(this.repository);

  Future<BabyProductScan> execute({
    required File file,
    required String userId,
    required String language,
    String? manualInfo,
  }) {
    return repository.analyzeProduct(
      file: file,
      userId: userId,
      language: language,
      manualInfo: manualInfo,
    );
  }
}

class ShoppingGetScanHistoryUseCase {
  final ShoppingRepository repository;
  ShoppingGetScanHistoryUseCase(this.repository);

  Stream<List<BabyProductScan>> execute(String userId) {
    return repository.getScanHistory(userId);
  }
}

class ShoppingToggleFavoriteScanUseCase {
  final ShoppingRepository repository;
  ShoppingToggleFavoriteScanUseCase(this.repository);

  Future<void> execute(String scanId, bool isFavorite) {
    return repository.toggleFavoriteScan(scanId, isFavorite);
  }
}

class ShoppingGetListUseCase {
  final ShoppingRepository repository;
  ShoppingGetListUseCase(this.repository);

  Stream<List<ShoppingItem>> execute(String userId) {
    return repository.getShoppingList(userId);
  }
}

class ShoppingAddItemUseCase {
  final ShoppingRepository repository;
  ShoppingAddItemUseCase(this.repository);

  Future<void> execute(ShoppingItem item, String userId) {
    return repository.addShoppingItem(item, userId);
  }
}

class ShoppingUpdateItemUseCase {
  final ShoppingRepository repository;
  ShoppingUpdateItemUseCase(this.repository);

  Future<void> execute(ShoppingItem item, String userId) {
    return repository.updateShoppingItem(item, userId);
  }
}

class ShoppingDeleteItemUseCase {
  final ShoppingRepository repository;
  ShoppingDeleteItemUseCase(this.repository);

  Future<void> execute(String itemId, String userId) {
    return repository.deleteShoppingItem(itemId, userId);
  }
}
