import '../entities/baby_name.dart';
import '../repositories/baby_name_repository.dart';

class GetFavoriteBabyNamesUseCase {
  final BabyNameRepository repository;
  GetFavoriteBabyNamesUseCase(this.repository);

  Stream<List<BabyName>> execute(String userId) {
    return repository.getFavorites(userId);
  }
}

class ToggleFavoriteBabyNameUseCase {
  final BabyNameRepository repository;
  ToggleFavoriteBabyNameUseCase(this.repository);

  Future<void> execute(BabyName name, String userId, bool shouldSave) async {
    if (shouldSave) {
      await repository.saveFavorite(name, userId);
    } else {
      await repository.removeFavorite(name.name, userId);
    }
  }
}
