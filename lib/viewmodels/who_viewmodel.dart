import 'package:flutter/material.dart';
import '../models/health_event.dart';
import '../models/who_guideline.dart';
import '../services/who_repository.dart';
import '../data/who_guidelines_seeder.dart';

class WhoViewModel extends ChangeNotifier {
  final WhoRepository _repository = WhoRepository();

  HealthEvent? _todayEvent;
  List<WhoGuideline> _guidelines = [];
  bool _isLoading = false;
  String? _errorMessage;

  HealthEvent? get todayEvent => _todayEvent;
  List<WhoGuideline> get guidelines => _guidelines;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> init() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Ngarkojmë listën e udhëzimeve nga Seeder-i (lokale, s'duhet të bllokohet nga rrjeti)
    _guidelines = WhoGuidelineSeeder.getGuidelines();

    try {
      // Ngarkojmë eventin e ditës (Dinamik/Date-based nga repository)
      _todayEvent = await _repository.getTodayHealthEvent();
    } catch (e) {
      // Nëse dështon eventi i ditës, nuk bllokojmë shfaqjen e udhëzimeve
      debugPrint("Gabim gjatë marrjes së eventit të ditës: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<WhoGuideline> getFilteredGuidelines(String categoryKey, String searchQuery) {
    return _guidelines.where((g) {
      // Category filtering: Use internal key for logic
      bool matchesCategory = false;

      if (categoryKey == 'categoryAll') {
        matchesCategory = true;
      } else {
        // Map keys to seeder values
        final String internalCategory = _mapInternalKeyToSeederValue(categoryKey);
        matchesCategory = g.category == internalCategory;

        // Special case for Mental Health which might be tagged as 'Mendja' or 'Shëndeti Mendor'
        if (categoryKey == 'categoryMentalHealth' && g.category == 'Mendja') {
          matchesCategory = true;
        }
        if (categoryKey == 'categoryMind' && g.category == 'Shëndeti Mendor') {
          matchesCategory = true;
        }
      }

      // Search filtering: Check both Albanian and English titles
      final String query = searchQuery.toLowerCase();
      final bool matchesSearch = query.isEmpty ||
                                g.titleSq.toLowerCase().contains(query) ||
                                g.titleEn.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  String _mapInternalKeyToSeederValue(String key) {
    switch (key) {
      case 'categoryNutrition': return 'Ushqyerja';
      case 'categoryPhysicalActivity': return 'Aktiviteti Fizik';
      case 'categoryClinicalCare': return 'Kujdesi Klinik';
      case 'categoryMentalHealth': return 'Shëndeti Mendor';
      case 'categorySupplements': return 'Suplemente';
      case 'categorySafety': return 'Siguria';
      case 'categoryMind': return 'Mendja';
      case 'categoryPreparation': return 'Përgatitja';
      case 'categoryActivity': return 'Aktiviteti';
      default: return key;
    }
  }
}
