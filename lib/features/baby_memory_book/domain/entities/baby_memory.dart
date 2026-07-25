import 'package:cloud_firestore/cloud_firestore.dart';

enum MemoryCategory { pregnancy, birth, growth, milestone, family }

class BabyMemory {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String? mediaUrl;
  final String? videoUrl;
  final MemoryCategory category;
  final DateTime date;
  final String? babyAge;
  final DateTime createdAt;
  final bool isFavorite;

  BabyMemory({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    this.mediaUrl,
    this.videoUrl,
    required this.category,
    required this.date,
    this.babyAge,
    required this.createdAt,
    this.isFavorite = false,
  });
}
