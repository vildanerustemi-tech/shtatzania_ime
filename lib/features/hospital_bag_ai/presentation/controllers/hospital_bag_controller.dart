import 'package:flutter/material.dart';
import '../../domain/entities/hospital_bag_item.dart';
import '../../domain/usecases/hospital_bag_usecases.dart';

class HospitalBagController extends ChangeNotifier {
  final GenerateHospitalBagUseCase generateUseCase;
  final GetHospitalBagUseCase getUseCase;
  final UpdateHospitalBagUseCase updateUseCase;
  final SaveHospitalBagUseCase saveUseCase;

  HospitalBagController({
    required this.generateUseCase,
    required this.getUseCase,
    required this.updateUseCase,
    required this.saveUseCase,
  });

  HospitalBagChecklist? _checklist;
  HospitalBagChecklist? get checklist => _checklist;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  void loadChecklist(String userId) {
    getUseCase.execute(userId).listen((checklist) {
      _checklist = checklist;
      notifyListeners();
    });
  }

  Future<void> generateChecklist({
    required int pregnancyWeek,
    required String deliveryType,
    required String season,
    required String babyGender,
    required String hospitalStay,
    required String language,
    required String userId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newChecklist = await generateUseCase.execute(
        pregnancyWeek: pregnancyWeek,
        deliveryType: deliveryType,
        season: season,
        babyGender: babyGender,
        hospitalStay: hospitalStay,
        language: language,
      );

      final checklistWithUser = HospitalBagChecklist(
        id: userId,
        userId: userId,
        categories: newChecklist.categories,
        progress: 0.0,
        createdAt: DateTime.now(),
        deliveryType: deliveryType,
        season: season,
      );

      await saveUseCase.execute(checklistWithUser);
      _checklist = checklistWithUser;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleItem(String categoryTitle, String itemName) async {
    if (_checklist == null) return;

    final updatedCategories = _checklist!.categories.map((cat) {
      if (cat.title == categoryTitle) {
        final updatedItems = cat.items.map((item) {
          if (item.name == itemName) {
            return item.copyWith(isCompleted: !item.isCompleted);
          }
          return item;
        }).toList();
        return cat.copyWith(items: updatedItems);
      }
      return cat;
    }).toList();

    _updateChecklist(updatedCategories);
  }

  Future<void> addItem(String categoryTitle, HospitalBagItem item) async {
    if (_checklist == null) return;

    final updatedCategories = _checklist!.categories.map((cat) {
      if (cat.title == categoryTitle) {
        return cat.copyWith(items: [...cat.items, item]);
      }
      return cat;
    }).toList();

    _updateChecklist(updatedCategories);
  }

  Future<void> removeItem(String categoryTitle, String itemName) async {
    if (_checklist == null) return;

    final updatedCategories = _checklist!.categories.map((cat) {
      if (cat.title == categoryTitle) {
        final updatedItems = cat.items.where((item) => item.name != itemName).toList();
        return cat.copyWith(items: updatedItems);
      }
      return cat;
    }).toList();

    _updateChecklist(updatedCategories);
  }

  void _updateChecklist(List<HospitalBagCategory> categories) {
    int totalItems = 0;
    int completedItems = 0;

    for (var cat in categories) {
      totalItems += cat.items.length;
      completedItems += cat.items.where((i) => i.isCompleted).length;
    }

    final progress = totalItems > 0 ? completedItems / totalItems : 0.0;

    final updatedChecklist = HospitalBagChecklist(
      id: _checklist!.id,
      userId: _checklist!.userId,
      categories: categories,
      progress: progress,
      createdAt: _checklist!.createdAt,
      deliveryType: _checklist!.deliveryType,
      season: _checklist!.season,
    );

    updateUseCase.execute(updatedChecklist);
  }
}
