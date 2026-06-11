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

    try {
      // Ngarkojmë eventin e ditës (Dinamik/Date-based)
      _todayEvent = await _repository.getTodayHealthEvent();
      
      // Ngarkojmë listën e udhëzimeve (nga Seeder-i ekzistues)
      _guidelines = WhoGuidelineSeeder.getGuidelines();
      
    } catch (e) {
      _errorMessage = "Dështoi ngarkimi i të dhënave: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mund të shtohet logjikë për filtra nëse nevojitet
  List<WhoGuideline> getFilteredGuidelines(String category, String searchQuery) {
    return _guidelines.where((g) {
      final matchesCategory = category == 'Të gjitha' || g.category == category;
      final matchesSearch = g.titleSq.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }
}
