import 'package:flutter/material.dart';

class HealthEvent {
  final String id;
  final String date; // Formati "MM-DD"
  final String titleSq;
  final String titleEn;
  final String descriptionSq;
  final String descriptionEn;
  final String contentSq;
  final String contentEn;
  final String category;
  final String? source;
  final DateTime? lastUpdated;

  HealthEvent({
    required this.id,
    required this.date,
    required this.titleSq,
    required this.titleEn,
    required this.descriptionSq,
    required this.descriptionEn,
    required this.contentSq,
    required this.contentEn,
    required this.category,
    this.source,
    this.lastUpdated,
  });

  String getTitle(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'en'
        ? (titleEn.isNotEmpty ? titleEn : titleSq)
        : titleSq;
  }

  String getDescription(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'en'
        ? (descriptionEn.isNotEmpty ? descriptionEn : descriptionSq)
        : descriptionSq;
  }

  String getContent(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'en'
        ? (contentEn.isNotEmpty ? contentEn : contentSq)
        : contentSq;
  }

  factory HealthEvent.fromJson(Map<String, dynamic> json) {
    return HealthEvent(
      id: json['id'] ?? '',
      date: json['date'] ?? '',
      titleSq: json['titleSq'] ?? json['title'] ?? '',
      titleEn: json['titleEn'] ?? '',
      descriptionSq: json['descriptionSq'] ?? json['description'] ?? '',
      descriptionEn: json['descriptionEn'] ?? '',
      contentSq: json['contentSq'] ?? json['content'] ?? '',
      contentEn: json['contentEn'] ?? '',
      category: json['category'] ?? 'Shëndeti',
      source: json['source'],
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.tryParse(json['lastUpdated'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'titleSq': titleSq,
      'titleEn': titleEn,
      'descriptionSq': descriptionSq,
      'descriptionEn': descriptionEn,
      'contentSq': contentSq,
      'contentEn': contentEn,
      'category': category,
      'source': source,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }
}
