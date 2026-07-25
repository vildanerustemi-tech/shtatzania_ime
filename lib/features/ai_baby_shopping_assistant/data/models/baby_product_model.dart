import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/baby_product.dart';

class ProductAnalysisModel extends ProductAnalysis {
  ProductAnalysisModel({
    required super.productName,
    required super.category,
    required super.recommendedAge,
    required super.summary,
    required super.positivePoints,
    required super.thingsToCheck,
    required super.doctorQuestions,
    required super.rating,
  });

  factory ProductAnalysisModel.fromMap(Map<String, dynamic> map) {
    return ProductAnalysisModel(
      productName: map['productName'] ?? '',
      category: map['category'] ?? '',
      recommendedAge: map['recommendedAge'] ?? '',
      summary: map['summary'] ?? '',
      positivePoints: List<String>.from(map['positivePoints'] ?? []),
      thingsToCheck: List<String>.from(map['thingsToCheck'] ?? []),
      doctorQuestions: List<String>.from(map['doctorQuestions'] ?? []),
      rating: SafetyRating.values.firstWhere(
        (e) => e.toString().split('.').last == (map['rating'] ?? 'safe'),
        orElse: () => SafetyRating.safe,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productName': productName,
      'category': category,
      'recommendedAge': recommendedAge,
      'summary': summary,
      'positivePoints': positivePoints,
      'thingsToCheck': thingsToCheck,
      'doctorQuestions': doctorQuestions,
      'rating': rating.toString().split('.').last,
    };
  }
}

class BabyProductScanModel extends BabyProductScan {
  BabyProductScanModel({
    required super.id,
    required super.userId,
    super.imageUrl,
    required super.analysis,
    required super.createdAt,
    super.isFavorite,
  });

  factory BabyProductScanModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BabyProductScanModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      imageUrl: data['imageUrl'],
      analysis: ProductAnalysisModel.fromMap(data['analysis'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isFavorite: data['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'imageUrl': imageUrl,
      'analysis': (analysis as ProductAnalysisModel).toMap(),
      'createdAt': Timestamp.fromDate(createdAt),
      'isFavorite': isFavorite,
    };
  }
}

class ShoppingItemModel extends ShoppingItem {
  ShoppingItemModel({
    required super.id,
    required super.name,
    required super.category,
    super.isPurchased,
  });

  factory ShoppingItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ShoppingItemModel(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      isPurchased: data['isPurchased'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'isPurchased': isPurchased,
    };
  }
}
