import 'package:flutter/material.dart';
import '../../domain/entities/baby_name.dart';
import '../../domain/usecases/generate_names_usecase.dart';
import '../../domain/usecases/favorite_names_usecases.dart';

class BabyNamesController extends ChangeNotifier {
  final GenerateBabyNamesUseCase generateNamesUseCase;
  final GetFavoriteBabyNamesUseCase getFavoritesUseCase;
  final ToggleFavoriteBabyNameUseCase toggleFavoriteUseCase;

  BabyNamesController({
    required this.generateNamesUseCase,
    required this.getFavoritesUseCase,
    required this.toggleFavoriteUseCase,
  });

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  List<BabyName> _generatedNames = [];
  List<BabyName> get generatedNames => _generatedNames;

  List<BabyName> _favorites = [];
  List<BabyName> get favorites => _favorites;

  Future<void> generateNames({
    required String gender,
    required String language,
    required String style,
    required String origin,
    required List<String> meanings,
    String? motherPreferences,
    String? fatherPreferences,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _generatedNames = await generateNamesUseCase.execute(
        gender: gender,
        language: language,
        style: style,
        origin: origin,
        meanings: meanings,
        motherPreferences: motherPreferences,
        fatherPreferences: fatherPreferences,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void loadFavorites(String userId) {
    getFavoritesUseCase.execute(userId).listen((favs) {
      _favorites = favs;
      notifyListeners();
    });
  }

  Future<void> toggleFavorite(BabyName name, String userId) async {
    final isFav = _favorites.any((f) => f.name == name.name);
    try {
      await toggleFavoriteUseCase.execute(name, userId, !isFav);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  bool isFavorite(String name) {
    return _favorites.any((f) => f.name == name);
  }
}
