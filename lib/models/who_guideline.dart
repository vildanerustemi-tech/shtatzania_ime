class WhoGuideline {
  final int id;
  final String uid;
  final String category;
  final String titleSq;
  final String titleEn;
  final String contentSq;
  final String contentEn;
  final List<String> recommendationsSq;
  final List<String> recommendationsEn;
  final int weekFrom;
  final int weekTo;
  final GuidelineImportance importance;
  final String? iconPath;
  final String? referenceUrl;
  final List<String> tags;
  final DateTime lastUpdated;
  bool isFavorite;
  final int estimatedReadTime;
  final String disclaimerSq;
  final String disclaimerEn;

  WhoGuideline({
    int? id,
    String? uid,
    required this.category,
    required this.titleSq,
    required this.titleEn,
    required this.contentSq,
    required this.contentEn,
    this.recommendationsSq = const [],
    this.recommendationsEn = const [],
    this.disclaimerSq = "Ky informacion është vetëm për qëllime edukative dhe bazohet në udhëzimet e përgjithshme të OBSH-së. Nuk zëvendëson këshillën mjekësore profesionale.",
    this.disclaimerEn = "This information is for educational purposes only and is based on general WHO guidelines. It does not replace professional medical advice.",
    this.weekFrom = 1,
    this.weekTo = 40,
    this.importance = GuidelineImportance.medium,
    this.iconPath,
    this.referenceUrl,
    this.tags = const [],
    DateTime? lastUpdated,
    this.isFavorite = false,
    this.estimatedReadTime = 3,
  })  : this.id = id ?? DateTime.now().millisecondsSinceEpoch,
        this.uid = uid ?? titleEn.toLowerCase().replaceAll(' ', '-'),
        this.lastUpdated = lastUpdated ?? DateTime.now();

  WhoGuideline copyWith({
    int? id,
    String? uid,
    String? category,
    String? titleSq,
    String? titleEn,
    String? contentSq,
    String? contentEn,
    List<String>? recommendationsSq,
    List<String>? recommendationsEn,
    int? weekFrom,
    int? weekTo,
    GuidelineImportance? importance,
    String? iconPath,
    String? referenceUrl,
    List<String>? tags,
    DateTime? lastUpdated,
    bool? isFavorite,
    int? estimatedReadTime,
    String? disclaimerSq,
    String? disclaimerEn,
  }) {
    return WhoGuideline(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      category: category ?? this.category,
      titleSq: titleSq ?? this.titleSq,
      titleEn: titleEn ?? this.titleEn,
      contentSq: contentSq ?? this.contentSq,
      contentEn: contentEn ?? this.contentEn,
      recommendationsSq: recommendationsSq ?? this.recommendationsSq,
      recommendationsEn: recommendationsEn ?? this.recommendationsEn,
      weekFrom: weekFrom ?? this.weekFrom,
      weekTo: weekTo ?? this.weekTo,
      importance: importance ?? this.importance,
      iconPath: iconPath ?? this.iconPath,
      referenceUrl: referenceUrl ?? this.referenceUrl,
      tags: tags ?? this.tags,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isFavorite: isFavorite ?? this.isFavorite,
      estimatedReadTime: estimatedReadTime ?? this.estimatedReadTime,
      disclaimerSq: disclaimerSq ?? this.disclaimerSq,
      disclaimerEn: disclaimerEn ?? this.disclaimerEn,
    );
  }
}

enum GuidelineImportance {
  low,
  medium,
  high,
  critical,
}
