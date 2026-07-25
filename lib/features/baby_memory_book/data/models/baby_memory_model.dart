import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/baby_memory.dart';

class BabyMemoryModel extends BabyMemory {
  BabyMemoryModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.description,
    super.mediaUrl,
    super.videoUrl,
    required super.category,
    required super.date,
    super.babyAge,
    required super.createdAt,
    super.isFavorite,
  });

  factory BabyMemoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BabyMemoryModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      mediaUrl: data['mediaUrl'],
      videoUrl: data['videoUrl'],
      category: MemoryCategory.values.firstWhere(
        (e) => e.toString().split('.').last == data['category'],
        orElse: () => MemoryCategory.growth,
      ),
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      babyAge: data['babyAge'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isFavorite: data['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'mediaUrl': mediaUrl,
      'videoUrl': videoUrl,
      'category': category.toString().split('.').last,
      'date': Timestamp.fromDate(date),
      'babyAge': babyAge,
      'createdAt': Timestamp.fromDate(createdAt),
      'isFavorite': isFavorite,
    };
  }

  factory BabyMemoryModel.fromEntity(BabyMemory entity) {
    return BabyMemoryModel(
      id: entity.id,
      userId: entity.userId,
      title: entity.title,
      description: entity.description,
      mediaUrl: entity.mediaUrl,
      videoUrl: entity.videoUrl,
      category: entity.category,
      date: entity.date,
      babyAge: entity.babyAge,
      createdAt: entity.createdAt,
      isFavorite: entity.isFavorite,
    );
  }
}
