import 'dart:io';
import '../entities/baby_memory.dart';
import '../repositories/baby_memory_repository.dart';

class BabyMemoryGetUseCase {
  final BabyMemoryRepository repository;
  BabyMemoryGetUseCase(this.repository);

  Future<List<BabyMemory>> execute(String userId) {
    return repository.getMemories(userId);
  }
}

class BabyMemoryAddUseCase {
  final BabyMemoryRepository repository;
  BabyMemoryAddUseCase(this.repository);

  Future<void> execute(BabyMemory memory, File? imageFile) {
    return repository.addMemory(memory, imageFile);
  }
}

class BabyMemoryDeleteUseCase {
  final BabyMemoryRepository repository;
  BabyMemoryDeleteUseCase(this.repository);

  Future<void> execute(String memoryId) {
    return repository.deleteMemory(memoryId);
  }
}
