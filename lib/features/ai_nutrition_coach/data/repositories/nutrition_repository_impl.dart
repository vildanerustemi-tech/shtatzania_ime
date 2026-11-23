import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/nutrition_entry.dart';
import '../../domain/entities/nutrition_plan.dart';
import '../../domain/entities/nutrition_profile.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/repositories/nutrition_repository.dart';
import '../models/nutrition_entry_model.dart';
import '../models/nutrition_profile_model.dart';
import '../services/ai_nutrition_service.dart';

class NutritionRepositoryImpl implements NutritionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AINutritionService _aiService;

  NutritionRepositoryImpl(this._aiService);

  @override
  Future<NutritionPlan> getDailyNutritionPlan({
    required NutritionProfile profile,
    required String language,
  }) async {
    final profileModel = NutritionProfileModel(
      userId: profile.userId,
      pregnancyWeek: profile.pregnancyWeek,
      babyAgeMonths: profile.babyAgeMonths,
      height: profile.height,
      weight: profile.weight,
      activityLevel: profile.activityLevel,
      preferences: profile.preferences,
      allergies: profile.allergies,
      restrictions: profile.restrictions,
    );

    final data = await _aiService.getDailyPlan(
      profile: profileModel,
      language: language,
    );

    return NutritionPlan(
      dailyPlan: data['dailyPlan'] ?? '',
      meals: (data['meals'] as List? ?? []).map((m) => MealSuggestion(
        type: m['type'] ?? '',
        name: m['name'] ?? '',
        description: m['description'] ?? '',
        ingredients: List<String>.from(m['ingredients'] ?? []),
      )).toList(),
      snacks: List<String>.from(data['snacks'] ?? []),
      hydrationTips: List<String>.from(data['hydrationTips'] ?? []),
    );
  }

  @override
  Future<String> analyzeFoodPhoto({
    required File image,
    required String language,
    required int? pregnancyWeek,
    NutritionProfile? profile,
  }) async {
    NutritionProfileModel? profileModel;
    if (profile != null) {
      profileModel = NutritionProfileModel(
        userId: profile.userId,
        pregnancyWeek: profile.pregnancyWeek,
        babyAgeMonths: profile.babyAgeMonths,
        height: profile.height,
        weight: profile.weight,
        activityLevel: profile.activityLevel,
        preferences: profile.preferences,
        allergies: profile.allergies,
        restrictions: profile.restrictions,
      );
    }

    return _aiService.analyzeFood(
      image: image,
      language: language,
      week: pregnancyWeek,
      profile: profileModel,
    );
  }

  @override
  Future<Recipe?> generateRecipe({
    required List<String> ingredients,
    required NutritionProfile profile,
    required String language,
  }) async {
    final profileModel = NutritionProfileModel(
      userId: profile.userId,
      pregnancyWeek: profile.pregnancyWeek,
      babyAgeMonths: profile.babyAgeMonths,
      height: profile.height,
      weight: profile.weight,
      activityLevel: profile.activityLevel,
      preferences: profile.preferences,
      allergies: profile.allergies,
      restrictions: profile.restrictions,
    );

    final data = await _aiService.generateRecipe(
      ingredients: ingredients,
      profile: profileModel,
      language: language,
    );

    return Recipe.fromJson(data);
  }

  @override
  Future<void> saveNutritionEntry(NutritionEntry entry) async {
    final model = NutritionEntryModel(
      id: entry.id,
      userId: entry.userId,
      mealType: entry.mealType,
      foodItems: entry.foodItems,
      notes: entry.notes,
      pregnancyWeek: entry.pregnancyWeek,
      waterIntake: entry.waterIntake,
      createdAt: entry.createdAt,
    );

    await _firestore
        .collection('users')
        .doc(entry.userId)
        .collection('nutrition_entries')
        .add(model.toMap());
  }

  @override
  Stream<List<NutritionEntry>> getNutritionEntries(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('nutrition_entries')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NutritionEntryModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<NutritionProfile?> getNutritionProfile(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).collection('nutrition_profile').doc('current').get();
    if (!doc.exists) return null;
    return NutritionProfileModel.fromMap(doc.data()!, userId);
  }

  @override
  Future<void> saveNutritionProfile(NutritionProfile profile) async {
    final model = NutritionProfileModel(
      userId: profile.userId,
      pregnancyWeek: profile.pregnancyWeek,
      babyAgeMonths: profile.babyAgeMonths,
      height: profile.height,
      weight: profile.weight,
      activityLevel: profile.activityLevel,
      preferences: profile.preferences,
      allergies: profile.allergies,
      restrictions: profile.restrictions,
    );

    await _firestore
        .collection('users')
        .doc(profile.userId)
        .collection('nutrition_profile')
        .doc('current')
        .set(model.toMap());
  }
}
