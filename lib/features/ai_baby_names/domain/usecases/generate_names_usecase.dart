import '../entities/baby_name.dart';
import '../repositories/baby_name_repository.dart';

class GenerateBabyNamesUseCase {
  final BabyNameRepository repository;

  GenerateBabyNamesUseCase(this.repository);

  Future<List<BabyName>> execute({
    required String gender,
    required String language,
    required String style,
    required String origin,
    required List<String> meanings,
    String? motherPreferences,
    String? fatherPreferences,
  }) {
    return repository.generateNames(
      gender: gender,
      language: language,
      style: style,
      origin: origin,
      meanings: meanings,
      motherPreferences: motherPreferences,
      fatherPreferences: fatherPreferences,
    );
  }
}
