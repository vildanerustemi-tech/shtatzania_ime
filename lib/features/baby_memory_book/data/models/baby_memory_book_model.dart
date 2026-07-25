import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/baby_memory_book.dart';
import 'baby_memory_model.dart';

class BabyMemoryBookModel extends BabyMemoryBook {
  BabyMemoryBookModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.generatedStory,
    super.coverImageUrl,
    required super.memories,
    required super.createdAt,
  });

  factory BabyMemoryBookModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BabyMemoryBookModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      generatedStory: data['generatedStory'] ?? '',
      coverImageUrl: data['coverImageUrl'],
      memories: (data['memories'] as List? ?? [])
          .map((m) => BabyMemoryModel.fromFirestore(m as DocumentSnapshot))
          .toList(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'generatedStory': generatedStory,
      'coverImageUrl': coverImageUrl,
      // Store IDs or snapshots depending on strategy. 
      // For this implementation, we store IDs to keep it simple or full maps if embedded.
      'memoryIds': memories.map((m) => m.id).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
