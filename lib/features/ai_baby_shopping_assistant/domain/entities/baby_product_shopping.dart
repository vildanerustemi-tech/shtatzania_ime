enum SafetyRating { safe, cautious, attention }

class ProductAnalysis {
  final String productName;
  final String category;
  final String recommendedAge;
  final String summary;
  final List<String> positivePoints;
  final List<String> thingsToCheck;
  final List<String> doctorQuestions;
  final SafetyRating rating;

  ProductAnalysis({
    required this.productName,
    required this.category,
    required this.recommendedAge,
    required this.summary,
    required this.positivePoints,
    required this.thingsToCheck,
    required this.doctorQuestions,
    required this.rating,
  });
}

class BabyProductScan {
  final String id;
  final String userId;
  final String? imageUrl;
  final ProductAnalysis analysis;
  final DateTime createdAt;
  final bool isFavorite;

  BabyProductScan({
    required this.id,
    required this.userId,
    this.imageUrl,
    required this.analysis,
    required this.createdAt,
    this.isFavorite = false,
  });
}

class ShoppingListItem {
  final String id;
  final String name;
  final String category;
  final bool isPurchased;

  ShoppingListItem({
    required this.id,
    required this.name,
    required this.category,
    this.isPurchased = false,
  });

  ShoppingListItem copyWith({
    String? id,
    String? name,
    String? category,
    bool? isPurchased,
  }) {
    return ShoppingListItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      isPurchased: isPurchased ?? this.isPurchased,
    );
  }
}
