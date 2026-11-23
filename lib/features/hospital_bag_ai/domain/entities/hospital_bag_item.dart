class HospitalBagItem {
  final String id;
  final String name;
  final String description;
  final String priority; // 'high', 'medium', 'low'
  final bool isCompleted;

  HospitalBagItem({
    required this.id,
    required this.name,
    required this.description,
    required this.priority,
    this.isCompleted = false,
  });

  HospitalBagItem copyWith({
    String? id,
    String? name,
    String? description,
    String? priority,
    bool? isCompleted,
  }) {
    return HospitalBagItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class HospitalBagCategory {
  final String title;
  final List<HospitalBagItem> items;

  HospitalBagCategory({
    required this.title,
    required this.items,
  });

  HospitalBagCategory copyWith({
    String? title,
    List<HospitalBagItem>? items,
  }) {
    return HospitalBagCategory(
      title: title ?? this.title,
      items: items ?? this.items,
    );
  }
}

class HospitalBagChecklist {
  final String id;
  final String userId;
  final List<HospitalBagCategory> categories;
  final double progress;
  final DateTime createdAt;
  final String deliveryType;
  final String season;

  HospitalBagChecklist({
    required this.id,
    required this.userId,
    required this.categories,
    required this.progress,
    required this.createdAt,
    required this.deliveryType,
    required this.season,
  });

  HospitalBagChecklist copyWith({
    String? id,
    String? userId,
    List<HospitalBagCategory>? categories,
    double? progress,
    DateTime? createdAt,
    String? deliveryType,
    String? season,
  }) {
    return HospitalBagChecklist(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categories: categories ?? this.categories,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      deliveryType: deliveryType ?? this.deliveryType,
      season: season ?? this.season,
    );
  }
}
