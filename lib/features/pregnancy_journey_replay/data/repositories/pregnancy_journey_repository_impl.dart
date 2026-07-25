import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/pregnancy_memory.dart';
import '../../domain/entities/pregnancy_replay.dart';
import '../../domain/repositories/pregnancy_journey_repository.dart';
import '../models/pregnancy_memory_model.dart';
import '../models/pregnancy_replay_model.dart';
import '../services/ai_journey_service.dart';

class PregnancyJourneyRepositoryImpl implements PregnancyJourneyRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AIJourneyService _aiService;

  PregnancyJourneyRepositoryImpl(this._aiService);

  @override
  Future<void> addMemory({
    required int week,
    required MemoryType type,
    required String description,
    File? mediaFile,
    required String userId,
  }) async {
    final String memoryId = const Uuid().v4();
    String? mediaUrl;

    if (mediaFile != null) {
      final String extension = mediaFile.path.split('.').last;
      final String storagePath = 'pregnancy_memories/$userId/$memoryId.$extension';
      final TaskSnapshot uploadTask = await _storage.ref(storagePath).putFile(mediaFile);
      mediaUrl = await uploadTask.ref.getDownloadURL();
    }

    final PregnancyMemoryModel model = PregnancyMemoryModel(
      id: memoryId,
      userId: userId,
      pregnancyWeek: week,
      type: type,
      mediaUrl: mediaUrl,
      description: description,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('pregnancy_memories')
        .doc(memoryId)
        .set(model.toMap());
  }

  @override
  Stream<List<PregnancyMemory>> getMemories(String userId) {
    return _firestore
        .collection('pregnancy_memories')
        .where('userId', isEqualTo: userId)
        .orderBy('week', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PregnancyMemoryModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<PregnancyReplay> generateReplay({
    required List<PregnancyMemory> memories,
    required String userId,
    required String language,
  }) async {
    final List<PregnancyMemoryModel> memoryModels = memories
        .map((m) => PregnancyMemoryModel(
              id: m.id,
              userId: m.userId,
              pregnancyWeek: m.pregnancyWeek,
              type: m.type,
              mediaUrl: m.mediaUrl,
              description: m.description,
              createdAt: m.createdAt,
            ))
        .toList();

    final aiResult = await _aiService.generateJourneyStory(
      memories: memoryModels,
      language: language,
    );

    final String replayId = const Uuid().v4();
    final PregnancyReplayModel replayModel = PregnancyReplayModel(
      id: replayId,
      userId: userId,
      title: aiResult['title'] ?? 'Rrugëtimi im',
      story: aiResult['story'] ?? '',
      weeklyHighlights: List<String>.from(aiResult['weeklyHighlights'] ?? []),
      emotionalMoments: List<String>.from(aiResult['emotionalMoments'] ?? []),
      captions: List<String>.from(aiResult['captions'] ?? []),
      includedMemories: memories,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('pregnancy_replays')
        .doc(replayId)
        .set(replayModel.toMap());

    return replayModel;
  }

  @override
  Stream<List<PregnancyReplay>> getReplays(String userId) {
    return _firestore
        .collection('pregnancy_replays')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PregnancyReplayModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<void> deleteMemory(String memoryId) async {
    final doc = await _firestore.collection('pregnancy_memories').doc(memoryId).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final String? mediaUrl = data['mediaUrl'];
      if (mediaUrl != null) {
        try {
          await _storage.refFromURL(mediaUrl).delete();
        } catch (_) {}
      }
    }
    await _firestore.collection('pregnancy_memories').doc(memoryId).delete();
  }
}
