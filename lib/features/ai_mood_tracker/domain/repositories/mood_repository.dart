import '../entities/mood_entry.dart';

abstract class MoodRepository {
  Future<void> addMoodEntry(MoodEntry entry);
  Stream<List<MoodEntry>> getMoodEntries(String userId);
  Future<void> deleteMoodEntry(String entryId);
  Future<String> getAIEmotionalSupport({
    required List<MoodEntry> history,
    required String currentNotes,
    required int pregnancyWeek,
    required String language,
  });
}
