import 'baby_memory.dart';

class BabyMemoryBook {
  final String id;
  final String userId;
  final String title;
  final String generatedStory;
  final String? coverImageUrl;
  final List<BabyMemory> memories;
  final DateTime createdAt;

  BabyMemoryBook({
    required this.id,
    required this.userId,
    required this.title,
    required this.generatedStory,
    this.coverImageUrl,
    required this.memories,
    required this.createdAt,
  });
}
