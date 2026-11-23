import 'dart:io';
import '../entities/nutrition_profile.dart';
import '../entities/nutrition_plan.dart';
import '../entities/nutrition_entry.dart';
import '../entities/recipe.dart';

abstract class NutritionRepository {
  Future<NutritionPlan> getDailyNutritionPlan({
    required NutritionProfile profile,
    required String language,
  });

  Future<String> analyzeFoodPhoto({
    required File image,
    required String language,
    required int? pregnancyWeek,
    NutritionProfile? profile, // Added profile for safety context (allergies)
  });

  Future<Recipe?> generateRecipe({
    required List<String> ingredients,
    required NutritionProfile profile,
    required String language,
  });

  Future<void> saveNutritionEntry(NutritionEntry entry);
  Stream<List<NutritionEntry>> getNutritionEntries(String userId);

  Future<NutritionProfile?> getNutritionProfile(String userId);
  Future<void> saveNutritionProfile(NutritionProfile profile);
}
