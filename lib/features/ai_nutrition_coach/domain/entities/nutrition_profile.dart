class NutritionProfile {
  final String userId;
  final int? pregnancyWeek;
  final int? babyAgeMonths; // for postpartum
  final double? height;
  final double? weight;
  final String activityLevel; // sedentary, light, moderate, active
  final List<String> preferences;
  final List<String> allergies;
  final List<String> restrictions;

  NutritionProfile({
    required this.userId,
    this.pregnancyWeek,
    this.babyAgeMonths,
    this.height,
    this.weight,
    required this.activityLevel,
    required this.preferences,
    required this.allergies,
    required this.restrictions,
  });
}
