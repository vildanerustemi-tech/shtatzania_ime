import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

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

  static String getLocalizedCategory(BuildContext context, String category) {
    final l10n = AppLocalizations.of(context)!;
    switch (category) {
      case 'Ushqyerja': return l10n.categoryNutrition;
      case 'Aktiviteti Fizik': return l10n.categoryPhysicalActivity;
      case 'Kujdesi Klinik': return l10n.categoryClinicalCare;
      case 'Shëndeti Mendor': return l10n.categoryMentalHealth;
      case 'Mendja': return l10n.categoryMind;
      case 'Suplemente': return l10n.categorySupplements;
      case 'Siguria': return l10n.categorySafety;
      case 'Përgatitja': return l10n.categoryPreparation;
      case 'Aktiviteti': return l10n.categoryActivity;
      default: return category;
    }
  }

  static Color getCategoryColor(String category) {
    switch (category) {
      case 'Ushqyerja': return const Color(0xFF6BCB77);
      case 'Aktiviteti Fizik': return const Color(0xFF4D96FF);
      case 'Kujdesi Klinik': return const Color(0xFFFF6B6B);
      case 'Shëndeti Mendor':
      case 'Mendja': return const Color(0xFF9B72AA);
      case 'Suplemente': return const Color(0xFFFBA85C);
      case 'Siguria': return const Color(0xFF4B4B4B);
      case 'Përgatitja': return const Color(0xFFE8A0BF);
      case 'Aktiviteti': return const Color(0xFFF9D5A7);
      default: return const Color(0xFFFF5F9E);
    }
  }
}

enum GuidelineImportance {
  low,
  medium,
  high,
  critical,
}
