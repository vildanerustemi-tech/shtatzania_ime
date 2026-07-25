import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/pregnancy_replay.dart';
import 'pregnancy_memory_model.dart';

class PregnancyReplayModel extends PregnancyReplay {
  PregnancyReplayModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.story,
    required super.weeklyHighlights,
    required super.emotionalMoments,
    required super.captions,
    required super.includedMemories,
    required super.createdAt,
  });

  factory PregnancyReplayModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PregnancyReplayModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      story: data['story'] ?? '',
      weeklyHighlights: List<String>.from(data['weeklyHighlights'] ?? []),
      emotionalMoments: List<String>.from(data['emotionalMoments'] ?? []),
      captions: List<String>.from(data['captions'] ?? []),
      includedMemories: (data['includedMemories'] as List? ?? [])
          .map((m) => PregnancyMemoryModel.fromFirestore(m as DocumentSnapshot))
          .toList(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'story': story,
      'weeklyHighlights': weeklyHighlights,
      'emotionalMoments': emotionalMoments,
      'captions': captions,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
