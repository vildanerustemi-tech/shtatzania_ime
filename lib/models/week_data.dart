import 'package:flutter/material.dart';

class WeekData {
  final int week;
  final String babyDevelopmentSq;
  final String babyDevelopmentEn;
  final String fullTextSq;
  final String fullTextEn;
  final String motherChangesSq;
  final String motherChangesEn;
  final String tipSq;
  final String tipEn;
  final String babySizeSq;
  final String babySizeEn;
  final String babyWeight;
  final String babyLength;
  final String fruitImage;

  WeekData({
    required this.week,
    required this.babyDevelopmentSq,
    required this.babyDevelopmentEn,
    required this.fullTextSq,
    required this.fullTextEn,
    required this.motherChangesSq,
    required this.motherChangesEn,
    required this.tipSq,
    required this.tipEn,
    required this.babySizeSq,
    required this.babySizeEn,
    required this.babyWeight,
    required this.babyLength,
    required this.fruitImage,
  });

  String get motherChanges => motherChangesSq;
  String get tip => tipSq;

  String getBabyDevelopment(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'en'
        ? (babyDevelopmentEn.isNotEmpty ? babyDevelopmentEn : babyDevelopmentSq)
        : babyDevelopmentSq;
  }

  String getFullText(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'en'
        ? (fullTextEn.isNotEmpty ? fullTextEn : fullTextSq)
        : fullTextSq;
  }

  String getMotherChanges(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'en'
        ? (motherChangesEn.isNotEmpty ? motherChangesEn : motherChangesSq)
        : motherChangesSq;
  }

  String getTip(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'en'
        ? (tipEn.isNotEmpty ? tipEn : tipSq)
        : tipSq;
  }

  String getBabySize(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'en'
        ? (babySizeEn.isNotEmpty ? babySizeEn : babySizeSq)
        : babySizeSq;
  }
}
