import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/hospital_bag_item.dart';

class HospitalBagItemModel extends HospitalBagItem {
  HospitalBagItemModel({
    required super.id,
    required super.name,
    required super.description,
    required super.priority,
    super.isCompleted,
  });

  factory HospitalBagItemModel.fromMap(Map<String, dynamic> map, String id) {
    return HospitalBagItemModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      priority: map['priority'] ?? 'medium',
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'priority': priority,
      'isCompleted': isCompleted,
    };
  }
}

class HospitalBagCategoryModel extends HospitalBagCategory {
  HospitalBagCategoryModel({
    required super.title,
    required List<HospitalBagItemModel> super.items,
  });

  factory HospitalBagCategoryModel.fromMap(Map<String, dynamic> map) {
    return HospitalBagCategoryModel(
      title: map['title'] ?? '',
      items: (map['items'] as List? ?? [])
          .map((item) => HospitalBagItemModel.fromMap(item, DateTime.now().millisecondsSinceEpoch.toString())) // Temporary ID if needed
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'items': items.map((item) => (item as HospitalBagItemModel).toMap()).toList(),
    };
  }
}

class HospitalBagChecklistModel extends HospitalBagChecklist {
  HospitalBagChecklistModel({
    required super.id,
    required super.userId,
    required List<HospitalBagCategoryModel> super.categories,
    required super.progress,
    required super.createdAt,
    required super.deliveryType,
    required super.season,
  });

  factory HospitalBagChecklistModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HospitalBagChecklistModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      categories: (data['categories'] as List? ?? [])
          .map((cat) => HospitalBagCategoryModel.fromMap(cat))
          .toList(),
      progress: (data['progress'] as num? ?? 0.0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      deliveryType: data['deliveryType'] ?? '',
      season: data['season'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'categories': categories.map((cat) => (cat as HospitalBagCategoryModel).toMap()).toList(),
      'progress': progress,
      'createdAt': Timestamp.fromDate(createdAt),
      'deliveryType': deliveryType,
      'season': season,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
