class NutritionEntry {
  final String id;
  final String userId;
  final String mealType; // Breakfast, Lunch, Dinner, Snack
  final List<String> foodItems;
  final String notes;
  final int? pregnancyWeek;
  final double? waterIntake; // in liters
  final DateTime createdAt;

  NutritionEntry({
    required this.id,
    required this.userId,
    required this.mealType,
    required this.foodItems,
    required this.notes,
    this.pregnancyWeek,
    this.waterIntake,
    required this.createdAt,
  });
}
