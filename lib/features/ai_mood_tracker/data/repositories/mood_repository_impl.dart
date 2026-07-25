import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/mood_entry.dart';
import '../../domain/repositories/mood_repository.dart';
import '../models/mood_entry_model.dart';
import '../services/mood_service.dart';

class MoodRepositoryImpl implements MoodRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final MoodService _moodService;

  MoodRepositoryImpl(this._moodService);

  @override
  Future<void> addMoodEntry(MoodEntry entry) async {
    final model = MoodEntryModel.fromEntity(entry);
    await _firestore
        .collection('mood_entries')
        .doc(entry.id)
        .set(model.toMap());
  }

  @override
  Stream<List<MoodEntry>> getMoodEntries(String userId) {
    return _firestore
        .collection('mood_entries')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MoodEntryModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<void> deleteMoodEntry(String entryId) async {
    await _firestore.collection('mood_entries').doc(entryId).delete();
  }

  @override
  Future<String> getAIEmotionalSupport({
    required List<MoodEntry> history,
    required String currentNotes,
    required int pregnancyWeek,
    required String language,
  }) async {
    final historyModels = history
        .map((e) => MoodEntryModel.fromEntity(e))
        .toList();
    
    return await _moodService.getAIEmotionalSupport(
      history: historyModels,
      currentNotes: currentNotes,
      pregnancyWeek: pregnancyWeek,
      language: language,
    );
  }
}
