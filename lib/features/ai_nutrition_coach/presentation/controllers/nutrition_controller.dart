import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/nutrition_profile.dart';
import '../../domain/entities/nutrition_plan.dart';
import '../../domain/entities/nutrition_entry.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/usecases/nutrition_usecases.dart';

class NutritionController extends ChangeNotifier {
  final GetDailyNutritionPlanUseCase getDailyNutritionPlanUseCase;
  final AnalyzeFoodPhotoUseCase analyzeFoodPhotoUseCase;
  final GenerateRecipeUseCase generateRecipeUseCase;
  final SaveNutritionEntryUseCase saveNutritionEntryUseCase;
  final GetNutritionEntriesUseCase getNutritionEntriesUseCase;
  final GetNutritionProfileUseCase getNutritionProfileUseCase;
  final SaveNutritionProfileUseCase saveNutritionProfileUseCase;

  NutritionController({
    required this.getDailyNutritionPlanUseCase,
    required this.analyzeFoodPhotoUseCase,
    required this.generateRecipeUseCase,
    required this.saveNutritionEntryUseCase,
    required this.getNutritionEntriesUseCase,
    required this.getNutritionProfileUseCase,
    required this.saveNutritionProfileUseCase,
  });

  NutritionProfile? _profile;
  NutritionProfile? get profile => _profile;

  NutritionPlan? _currentPlan;
  NutritionPlan? get currentPlan => _currentPlan;

  List<NutritionEntry> _entries = [];
  List<NutritionEntry> get entries => _entries;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> init(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _profile = await getNutritionProfileUseCase.execute(userId);
      if (_profile != null) {
        // Load history if profile exists
        getNutritionEntriesUseCase.execute(userId).listen((data) {
          _entries = data;
          notifyListeners();
        });
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveProfile(NutritionProfile profile) async {
    _isLoading = true;
    notifyListeners();
    try {
      await saveNutritionProfileUseCase.execute(profile);
      _profile = profile;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> generateDailyPlan(String language) async {
    if (_profile == null) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentPlan = await getDailyNutritionPlanUseCase.execute(
        profile: _profile!,
        language: language,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> analyzeFood(File image, String language) async {
    _isLoading = true;
    notifyListeners();
    try {
      return await analyzeFoodPhotoUseCase.execute(
        image: image,
        language: language,
        pregnancyWeek: _profile?.pregnancyWeek,
        profile: _profile, // Passed profile for allergy context
      );
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Recipe?> getRecipe(List<String> ingredients, String language) async {
    if (_profile == null) return null;
    _isLoading = true;
    notifyListeners();
    try {
      return await generateRecipeUseCase.execute(
        ingredients: ingredients,
        profile: _profile!,
        language: language,
      );
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addEntry(NutritionEntry entry) async {
    try {
      await saveNutritionEntryUseCase.execute(entry);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
