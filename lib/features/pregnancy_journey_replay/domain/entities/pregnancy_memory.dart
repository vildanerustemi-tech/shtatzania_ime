enum MemoryType { photo, note, moment, document, video }

class PregnancyMemory {
  final String id;
  final String userId;
  final int pregnancyWeek;
  final MemoryType type;
  final String? mediaUrl;
  final String description;
  final DateTime createdAt;

  PregnancyMemory({
    required this.id,
    required this.userId,
    required this.pregnancyWeek,
    required this.type,
    this.mediaUrl,
    required this.description,
    required this.createdAt,
  });
}
