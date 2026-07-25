import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/nutrition_entry.dart';

class NutritionEntryModel extends NutritionEntry {
  NutritionEntryModel({
    required super.id,
    required super.userId,
    required super.mealType,
    required super.foodItems,
    required super.notes,
    super.pregnancyWeek,
    super.waterIntake,
    required super.createdAt,
  });

  factory NutritionEntryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NutritionEntryModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      mealType: data['mealType'] ?? '',
      foodItems: List<String>.from(data['foodItems'] ?? []),
      notes: data['notes'] ?? '',
      pregnancyWeek: data['pregnancyWeek'],
      waterIntake: (data['waterIntake'] as num?)?.toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'mealType': mealType,
      'foodItems': foodItems,
      'notes': notes,
      'pregnancyWeek': pregnancyWeek,
      'waterIntake': waterIntake,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
