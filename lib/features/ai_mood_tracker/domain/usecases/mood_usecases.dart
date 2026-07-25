import '../entities/mood_entry.dart';
import '../repositories/mood_repository.dart';

class AddMoodEntryUseCase {
  final MoodRepository repository;
  AddMoodEntryUseCase(this.repository);

  Future<void> execute(MoodEntry entry) {
    return repository.addMoodEntry(entry);
  }
}

class GetMoodEntriesUseCase {
  final MoodRepository repository;
  GetMoodEntriesUseCase(this.repository);

  Stream<List<MoodEntry>> execute(String userId) {
    return repository.getMoodEntries(userId);
  }
}

class GetAIEmotionalSupportUseCase {
  final MoodRepository repository;
  GetAIEmotionalSupportUseCase(this.repository);

  Future<String> execute({
    required List<MoodEntry> history,
    required String currentNotes,
    required int pregnancyWeek,
    required String language,
  }) {
    return repository.getAIEmotionalSupport(
      history: history,
      currentNotes: currentNotes,
      pregnancyWeek: pregnancyWeek,
      language: language,
    );
  }
}

class DeleteMoodEntryUseCase {
  final MoodRepository repository;
  DeleteMoodEntryUseCase(this.repository);

  Future<void> execute(String entryId) {
    return repository.deleteMoodEntry(entryId);
  }
}
