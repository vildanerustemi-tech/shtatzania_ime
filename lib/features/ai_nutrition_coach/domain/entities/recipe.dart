class Recipe {
  final String title;
  final String preparationTime;
  final List<String> ingredients;
  final List<String> steps;
  final String? nutritionBenefits;

  Recipe({
    required this.title,
    required this.preparationTime,
    required this.ingredients,
    required this.steps,
    this.nutritionBenefits,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      title: json['title'] ?? 'Recetë',
      preparationTime: json['preparationTime'] ?? '',
      ingredients: List<String>.from(json['ingredients'] ?? []),
      steps: List<String>.from(json['steps'] ?? []),
      nutritionBenefits: json['nutritionBenefits'],
    );
  }
}
