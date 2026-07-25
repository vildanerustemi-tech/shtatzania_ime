import 'package:flutter/material.dart';
import '../../domain/entities/mood_entry.dart';
import '../../domain/usecases/mood_usecases.dart';
import 'package:uuid/uuid.dart';

class MoodController extends ChangeNotifier {
  final AddMoodEntryUseCase addMoodEntryUseCase;
  final GetMoodEntriesUseCase getMoodEntriesUseCase;
  final GetAIEmotionalSupportUseCase getAIEmotionalSupportUseCase;
  final DeleteMoodEntryUseCase deleteMoodEntryUseCase;

  MoodController({
    required this.addMoodEntryUseCase,
    required this.getMoodEntriesUseCase,
    required this.getAIEmotionalSupportUseCase,
    required this.deleteMoodEntryUseCase,
  });

  List<MoodEntry> _entries = [];
  List<MoodEntry> get entries => _entries;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  void loadEntries(String userId) {
    getMoodEntriesUseCase.execute(userId).listen((data) {
      _entries = data;
      notifyListeners();
    }, onError: (e) {
      debugPrint("Error loading mood entries: $e");
      _error = e.toString();
      notifyListeners();
    });
  }

  Future<void> addMood({
    required String userId,
    required MoodType mood,
    required double energy,
    required double stress,
    required double sleep,
    required String notes,
    required int week,
    required String language,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      String? aiResponse;
      if (notes.isNotEmpty) {
        try {
          aiResponse = await getAIEmotionalSupportUseCase.execute(
            history: _entries,
            currentNotes: notes,
            pregnancyWeek: week,
            language: language,
          );
        } catch (aiEx) {
          debugPrint("AI Support Generation Failed: $aiEx");
          // We continue so the mood itself is saved even if AI fails
        }
      }

      final entry = MoodEntry(
        id: const Uuid().v4(),
        userId: userId,
        mood: mood,
        energyLevel: energy,
        stressLevel: stress,
        sleepQuality: sleep,
        notes: notes,
        aiResponse: aiResponse,
        pregnancyWeek: week,
        createdAt: DateTime.now(),
      );

      await addMoodEntryUseCase.execute(entry);
    } catch (e) {
      debugPrint("Failed to save mood entry: $e");
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteEntry(String entryId) async {
    try {
      await deleteMoodEntryUseCase.execute(entryId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
