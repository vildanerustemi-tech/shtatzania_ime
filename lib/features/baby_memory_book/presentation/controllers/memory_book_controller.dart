import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/baby_memory.dart';
import '../../domain/entities/baby_memory_book.dart';
import '../../domain/usecases/memory_usecases.dart';
import '../../domain/repositories/baby_memory_repository.dart';

class MemoryBookController extends ChangeNotifier {
  final BabyMemoryGetUseCase getMemoriesUseCase;
  final BabyMemoryAddUseCase addMemoryUseCase;
  final BabyMemoryDeleteUseCase deleteMemoryUseCase;
  final BabyMemoryRepository repository;

  MemoryBookController({
    required this.getMemoriesUseCase,
    required this.addMemoryUseCase,
    required this.deleteMemoryUseCase,
    required this.repository,
  });

  List<BabyMemory> _memories = [];
  List<BabyMemory> get memories => _memories;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> loadMemories(String userId, {bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final result = await getMemoriesUseCase.execute(userId);
      _memories = result;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMemory(BabyMemory memory, File? imageFile) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Execute the save process
      await addMemoryUseCase.execute(memory, imageFile);
      
      // Instead of full reload, we could insert locally for speed
      // but let's do a silent reload to ensure Firestore sync
      await loadMemories(memory.userId, silent: true);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteMemory(String memoryId, String userId) async {
    try {
      // Optimistic delete
      _memories.removeWhere((m) => m.id == memoryId);
      notifyListeners();
      
      await deleteMemoryUseCase.execute(memoryId);
    } catch (e) {
      _error = e.toString();
      // Reload on error to restore state
      await loadMemories(userId, silent: true);
    }
  }

  Future<BabyMemoryBook?> generateBook(String userId, String language) async {
    _isLoading = true;
    notifyListeners();

    try {
      final book = await repository.generateMemoryBook(userId, language);
      return book;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
