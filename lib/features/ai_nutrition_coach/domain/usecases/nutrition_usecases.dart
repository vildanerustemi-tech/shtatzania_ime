import 'dart:io';
import '../entities/nutrition_entry.dart';
import '../entities/nutrition_plan.dart';
import '../entities/nutrition_profile.dart';
import '../entities/recipe.dart';
import '../repositories/nutrition_repository.dart';

class GetDailyNutritionPlanUseCase {
  final NutritionRepository repository;
  GetDailyNutritionPlanUseCase(this.repository);

  Future<NutritionPlan> execute({required NutritionProfile profile, required String language}) {
    return repository.getDailyNutritionPlan(profile: profile, language: language);
  }
}

class AnalyzeFoodPhotoUseCase {
  final NutritionRepository repository;
  AnalyzeFoodPhotoUseCase(this.repository);

  Future<String> execute({
    required File image,
    required String language,
    int? pregnancyWeek,
    NutritionProfile? profile, // Added profile for safety context
  }) {
    return repository.analyzeFoodPhoto(
      image: image,
      language: language,
      pregnancyWeek: pregnancyWeek,
      profile: profile,
    );
  }
}

class GenerateRecipeUseCase {
  final NutritionRepository repository;
  GenerateRecipeUseCase(this.repository);

  Future<Recipe?> execute({required List<String> ingredients, required NutritionProfile profile, required String language}) {
    return repository.generateRecipe(ingredients: ingredients, profile: profile, language: language);
  }
}

class SaveNutritionEntryUseCase {
  final NutritionRepository repository;
  SaveNutritionEntryUseCase(this.repository);

  Future<void> execute(NutritionEntry entry) {
    return repository.saveNutritionEntry(entry);
  }
}

class GetNutritionEntriesUseCase {
  final NutritionRepository repository;
  GetNutritionEntriesUseCase(this.repository);

  Stream<List<NutritionEntry>> execute(String userId) {
    return repository.getNutritionEntries(userId);
  }
}

class GetNutritionProfileUseCase {
  final NutritionRepository repository;
  GetNutritionProfileUseCase(this.repository);

  Future<NutritionProfile?> execute(String userId) {
    return repository.getNutritionProfile(userId);
  }
}

class SaveNutritionProfileUseCase {
  final NutritionRepository repository;
  SaveNutritionProfileUseCase(this.repository);

  Future<void> execute(NutritionProfile profile) {
    return repository.saveNutritionProfile(profile);
  }
}
