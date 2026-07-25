import 'dart:io';
import '../entities/pregnancy_memory.dart';
import '../entities/pregnancy_replay.dart';
import '../repositories/pregnancy_journey_repository.dart';

class JourneyAddMemoryUseCase {
  final PregnancyJourneyRepository repository;
  JourneyAddMemoryUseCase(this.repository);

  Future<void> execute({
    required int week,
    required MemoryType type,
    required String description,
    File? mediaFile,
    required String userId,
  }) {
    return repository.addMemory(
      week: week,
      type: type,
      description: description,
      mediaFile: mediaFile,
      userId: userId,
    );
  }
}

class JourneyGetMemoriesUseCase {
  final PregnancyJourneyRepository repository;
  JourneyGetMemoriesUseCase(this.repository);

  Stream<List<PregnancyMemory>> execute(String userId) {
    return repository.getMemories(userId);
  }
}

class JourneyGenerateReplayUseCase {
  final PregnancyJourneyRepository repository;
  JourneyGenerateReplayUseCase(this.repository);

  Future<PregnancyReplay> execute({
    required List<PregnancyMemory> memories,
    required String userId,
    required String language,
  }) {
    return repository.generateReplay(
      memories: memories,
      userId: userId,
      language: language,
    );
  }
}

class JourneyGetReplaysUseCase {
  final PregnancyJourneyRepository repository;
  JourneyGetReplaysUseCase(this.repository);

  Stream<List<PregnancyReplay>> execute(String userId) {
    return repository.getReplays(userId);
  }
}

class JourneyDeleteMemoryUseCase {
  final PregnancyJourneyRepository repository;
  JourneyDeleteMemoryUseCase(this.repository);

  Future<void> execute(String memoryId) {
    return repository.deleteMemory(memoryId);
  }
}
