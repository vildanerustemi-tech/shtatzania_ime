import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/baby_memory.dart';
import '../../domain/entities/baby_memory_book.dart';
import '../../domain/repositories/baby_memory_repository.dart';
import '../models/baby_memory_model.dart';
import '../models/baby_memory_book_model.dart';
import '../services/ai_memory_service.dart';

class BabyMemoryRepositoryImpl implements BabyMemoryRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AIMemoryService _aiService;

  BabyMemoryRepositoryImpl(this._aiService);

  @override
  Future<List<BabyMemory>> getMemories(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('baby_memories')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs.map((doc) => BabyMemoryModel.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error getting baby memories: $e');
      rethrow;
    }
  }

  @override
  Future<void> addMemory(BabyMemory memory, File? imageFile) async {
    try {
      String? mediaUrl = memory.mediaUrl;

      if (imageFile != null) {
        debugPrint('Uploading image to Firebase Storage...');
        final String extension = imageFile.path.split('.').last;
        final String storagePath = 'baby_memories/${memory.userId}/${const Uuid().v4()}.$extension';
        final TaskSnapshot uploadTask = await _storage.ref(storagePath).putFile(imageFile);
        mediaUrl = await uploadTask.ref.getDownloadURL();
        debugPrint('Image uploaded successfully: $mediaUrl');
      }

      final model = BabyMemoryModel.fromEntity(memory).copyWith(mediaUrl: mediaUrl);
      final docId = const Uuid().v4();
      
      debugPrint('Saving memory to Firestore with ID: $docId');
      await _firestore.collection('baby_memories').doc(docId).set(model.toMap());
      debugPrint('Memory saved successfully to Firestore');
    } catch (e) {
      debugPrint('Error adding baby memory: $e');
      rethrow;
    }
  }

  @override
  Future<void> updateMemory(BabyMemory memory) async {
    try {
      final model = BabyMemoryModel.fromEntity(memory);
      await _firestore.collection('baby_memories').doc(model.id).update(model.toMap());
    } catch (e) {
      debugPrint('Error updating baby memory: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteMemory(String memoryId) async {
    try {
      final doc = await _firestore.collection('baby_memories').doc(memoryId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final String? mediaUrl = data['mediaUrl'];
        if (mediaUrl != null && mediaUrl.isNotEmpty) {
          try {
            await _storage.refFromURL(mediaUrl).delete();
          } catch (e) {
            debugPrint('Error deleting file from storage: $e');
          }
        }
      }
      await _firestore.collection('baby_memories').doc(memoryId).delete();
    } catch (e) {
      debugPrint('Error deleting baby memory: $e');
      rethrow;
    }
  }

  @override
  Future<BabyMemoryBook> generateMemoryBook(String userId, String language) async {
    try {
      final memories = await getMemories(userId);
      if (memories.isEmpty) throw Exception('Nuk u gjet asnjë kujtim për të gjeneruar librin');

      final List<Map<String, dynamic>> memoriesData = memories.map((m) => {
        'title': m.title,
        'description': m.description,
      }).toList();

      final story = await _aiService.generateStory(memories: memoriesData, language: language);

      return BabyMemoryBook(
        id: const Uuid().v4(),
        userId: userId,
        title: 'Ditar i Bebit tim',
        generatedStory: story,
        memories: memories,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      debugPrint('Error generating memory book: $e');
      rethrow;
    }
  }

  @override
  Future<void> saveMemoryBook(BabyMemoryBook book) async {
    // Implementation for saving the book metadata if needed
  }

  @override
  Future<List<BabyMemoryBook>> getMemoryBooks(String userId) async {
    return [];
  }
}

extension on BabyMemoryModel {
  BabyMemoryModel copyWith({String? mediaUrl}) {
    return BabyMemoryModel(
      id: id,
      userId: userId,
      title: title,
      description: description,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      videoUrl: videoUrl,
      category: category,
      date: date,
      babyAge: babyAge,
      createdAt: createdAt,
      isFavorite: isFavorite,
    );
  }
}
