import 'dart:io';
import '../entities/baby_memory.dart';
import '../entities/baby_memory_book.dart';

abstract class BabyMemoryRepository {
  Future<List<BabyMemory>> getMemories(String userId);
  Future<void> addMemory(BabyMemory memory, File? imageFile);
  Future<void> updateMemory(BabyMemory memory);
  Future<void> deleteMemory(String memoryId);
  
  Future<BabyMemoryBook> generateMemoryBook(String userId, String language);
  Future<void> saveMemoryBook(BabyMemoryBook book);
  Future<List<BabyMemoryBook>> getMemoryBooks(String userId);
}
