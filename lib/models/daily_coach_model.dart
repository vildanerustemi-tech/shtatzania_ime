import 'package:cloud_firestore/cloud_firestore.dart';

class DailyCoachAdvice {
  final String id;
  final String userId;
  final String languageCode;
  final DateTime date;
  final int pregnancyWeek;
  final String babyDevelopment;
  final String motherTip;
  final String foodRecommendation;
  final String activityAdvice;
  final String motivationalMessage;
  final bool isFavorite;
  final DateTime createdAt;

  DailyCoachAdvice({
    required this.id,
    required this.userId,
    required this.languageCode,
    required this.date,
    required this.pregnancyWeek,
    required this.babyDevelopment,
    required this.motherTip,
    required this.foodRecommendation,
    required this.activityAdvice,
    required this.motivationalMessage,
    this.isFavorite = false,
    required this.createdAt,
  });

  factory DailyCoachAdvice.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DailyCoachAdvice(
      id: doc.id,
      userId: data['userId'] ?? '',
      languageCode: data['languageCode'] ?? 'sq',
      date: (data['date'] as Timestamp).toDate(),
      pregnancyWeek: data['pregnancyWeek'] ?? 0,
      babyDevelopment: data['babyDevelopment'] ?? '',
      motherTip: data['motherTip'] ?? '',
      foodRecommendation: data['foodRecommendation'] ?? '',
      activityAdvice: data['activityAdvice'] ?? '',
      motivationalMessage: data['motivationalMessage'] ?? '',
      isFavorite: data['isFavorite'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'languageCode': languageCode,
      'date': Timestamp.fromDate(date),
      'pregnancyWeek': pregnancyWeek,
      'babyDevelopment': babyDevelopment,
      'motherTip': motherTip,
      'foodRecommendation': foodRecommendation,
      'activityAdvice': activityAdvice,
      'motivationalMessage': motivationalMessage,
      'isFavorite': isFavorite,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  DailyCoachAdvice copyWith({
    String? id,
    String? userId,
    String? languageCode,
    DateTime? date,
    int? pregnancyWeek,
    String? babyDevelopment,
    String? motherTip,
    String? foodRecommendation,
    String? activityAdvice,
    String? motivationalMessage,
    bool? isFavorite,
    DateTime? createdAt,

  }) {
    return DailyCoachAdvice(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      languageCode: languageCode ?? this.languageCode,
      date: date ?? this.date,
      pregnancyWeek: pregnancyWeek ?? this.pregnancyWeek,
      babyDevelopment: babyDevelopment ?? this.babyDevelopment,
      motherTip: motherTip ?? this.motherTip,
      foodRecommendation: foodRecommendation ?? this.foodRecommendation,
      activityAdvice: activityAdvice ?? this.activityAdvice,
      motivationalMessage: motivationalMessage ?? this.motivationalMessage,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
