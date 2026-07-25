import '../../domain/entities/nutrition_profile.dart';

class NutritionProfileModel extends NutritionProfile {
  NutritionProfileModel({
    required super.userId,
    super.pregnancyWeek,
    super.babyAgeMonths,
    super.height,
    super.weight,
    required super.activityLevel,
    required super.preferences,
    required super.allergies,
    required super.restrictions,
  });

  factory NutritionProfileModel.fromMap(Map<String, dynamic> map, String userId) {
    return NutritionProfileModel(
      userId: userId,
      pregnancyWeek: map['pregnancyWeek'],
      babyAgeMonths: map['babyAgeMonths'],
      height: (map['height'] as num?)?.toDouble(),
      weight: (map['weight'] as num?)?.toDouble(),
      activityLevel: map['activityLevel'] ?? 'moderate',
      preferences: List<String>.from(map['preferences'] ?? []),
      allergies: List<String>.from(map['allergies'] ?? []),
      restrictions: List<String>.from(map['restrictions'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pregnancyWeek': pregnancyWeek,
      'babyAgeMonths': babyAgeMonths,
      'height': height,
      'weight': weight,
      'activityLevel': activityLevel,
      'preferences': preferences,
      'allergies': allergies,
      'restrictions': restrictions,
    };
  }
}
