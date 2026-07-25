import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/mood_entry.dart';

class MoodEntryModel extends MoodEntry {
  MoodEntryModel({
    required super.id,
    required super.userId,
    required super.mood,
    required super.energyLevel,
    required super.stressLevel,
    required super.sleepQuality,
    required super.notes,
    super.aiResponse,
    required super.pregnancyWeek,
    required super.createdAt,
  });

  factory MoodEntryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MoodEntryModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      mood: MoodType.values.firstWhere(
        (e) => e.toString().split('.').last == data['mood'],
        orElse: () => MoodType.neutral,
      ),
      energyLevel: (data['energyLevel'] as num? ?? 3.0).toDouble(),
      stressLevel: (data['stressLevel'] as num? ?? 3.0).toDouble(),
      sleepQuality: (data['sleepQuality'] as num? ?? 3.0).toDouble(),
      notes: data['notes'] ?? '',
      aiResponse: data['aiResponse'],
      pregnancyWeek: data['pregnancyWeek'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'mood': mood.toString().split('.').last,
      'energyLevel': energyLevel,
      'stressLevel': stressLevel,
      'sleepQuality': sleepQuality,
      'notes': notes,
      'aiResponse': aiResponse,
      'pregnancyWeek': pregnancyWeek,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory MoodEntryModel.fromEntity(MoodEntry entity) {
    return MoodEntryModel(
      id: entity.id,
      userId: entity.userId,
      mood: entity.mood,
      energyLevel: entity.energyLevel,
      stressLevel: entity.stressLevel,
      sleepQuality: entity.sleepQuality,
      notes: entity.notes,
      aiResponse: entity.aiResponse,
      pregnancyWeek: entity.pregnancyWeek,
      createdAt: entity.createdAt,
    );
  }
}
