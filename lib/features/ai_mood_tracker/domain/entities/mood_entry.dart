import 'package:cloud_firestore/cloud_firestore.dart';

enum MoodType { happy, good, neutral, sad, anxious, overwhelmed }

class MoodEntry {
  final String id;
  final String userId;
  final MoodType mood;
  final double energyLevel; // 1-5
  final double stressLevel; // 1-5
  final double sleepQuality; // 1-5
  final String notes;
  final String? aiResponse;
  final int pregnancyWeek;
  final DateTime createdAt;

  MoodEntry({
    required this.id,
    required this.userId,
    required this.mood,
    required this.energyLevel,
    required this.stressLevel,
    required this.sleepQuality,
    required this.notes,
    this.aiResponse,
    required this.pregnancyWeek,
    required this.createdAt,
  });
}
