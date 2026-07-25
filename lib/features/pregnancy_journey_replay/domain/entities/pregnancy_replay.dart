import 'pregnancy_memory.dart';

class PregnancyReplay {
  final String id;
  final String userId;
  final String title;
  final String story;
  final List<String> weeklyHighlights;
  final List<String> emotionalMoments;
  final List<String> captions;
  final List<PregnancyMemory> includedMemories;
  final DateTime createdAt;

  PregnancyReplay({
    required this.id,
    required this.userId,
    required this.title,
    required this.story,
    required this.weeklyHighlights,
    required this.emotionalMoments,
    required this.captions,
    required this.includedMemories,
    required this.createdAt,
  });
}
