import '../entities/baby_name.dart';

abstract class BabyNameRepository {
  Future<List<BabyName>> generateNames({
    required String gender,
    required String language,
    required String style,
    required String origin,
    required List<String> meanings,
    String? motherPreferences,
    String? fatherPreferences,
  });

  Future<void> saveFavorite(BabyName name, String userId);
  Future<void> removeFavorite(String nameId, String userId);
  Stream<List<BabyName>> getFavorites(String userId);
}
