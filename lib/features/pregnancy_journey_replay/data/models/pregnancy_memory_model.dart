import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/pregnancy_memory.dart';

class PregnancyMemoryModel extends PregnancyMemory {
  PregnancyMemoryModel({
    required super.id,
    required super.userId,
    required super.pregnancyWeek,
    required super.type,
    super.mediaUrl,
    required super.description,
    required super.createdAt,
  });

  factory PregnancyMemoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return PregnancyMemoryModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      pregnancyWeek: data['week'] is int ? data['week'] : int.tryParse(data['week']?.toString() ?? '0') ?? 0,
      type: MemoryType.values.firstWhere(
        (e) => e.toString().split('.').last == data['type'],
        orElse: () => MemoryType.note,
      ),
      mediaUrl: data['mediaUrl'],
      description: data['description'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'week': pregnancyWeek,
      'type': type.toString().split('.').last,
      'mediaUrl': mediaUrl,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
