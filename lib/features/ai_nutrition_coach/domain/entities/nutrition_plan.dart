class NutritionPlan {
  final String dailyPlan;
  final List<MealSuggestion> meals;
  final List<String> snacks;
  final List<String> hydrationTips;

  NutritionPlan({
    required this.dailyPlan,
    required this.meals,
    required this.snacks,
    required this.hydrationTips,
  });
}

class MealSuggestion {
  final String type; // Breakfast, Lunch, Dinner
  final String name;
  final String description;
  final List<String> ingredients;

  MealSuggestion({
    required this.type,
    required this.name,
    required this.description,
    required this.ingredients,
  });
}
