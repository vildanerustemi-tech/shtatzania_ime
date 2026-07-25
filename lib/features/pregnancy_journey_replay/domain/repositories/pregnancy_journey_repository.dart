import 'dart:io';
import '../entities/pregnancy_memory.dart';
import '../entities/pregnancy_replay.dart';

abstract class PregnancyJourneyRepository {
  Future<void> addMemory({
    required int week,
    required MemoryType type,
    required String description,
    File? mediaFile,
    required String userId,
  });

  Stream<List<PregnancyMemory>> getMemories(String userId);

  Future<PregnancyReplay> generateReplay({
    required List<PregnancyMemory> memories,
    required String userId,
    required String language,
  });

  Stream<List<PregnancyReplay>> getReplays(String userId);

  Future<void> deleteMemory(String memoryId);
}
