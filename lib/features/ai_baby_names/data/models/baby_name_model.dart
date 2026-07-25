import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/baby_name.dart';

class BabyNameModel extends BabyName {
  BabyNameModel({
    required super.id,
    required super.name,
    required super.meaning,
    required super.origin,
    required super.pronunciation,
    required super.popularity,
    required super.whyChoose,
    required super.gender,
    super.isFavorite,
  });

  factory BabyNameModel.fromMap(Map<String, dynamic> map, String id) {
    return BabyNameModel(
      id: id,
      name: map['name'] ?? '',
      meaning: map['meaning'] ?? '',
      origin: map['origin'] ?? '',
      pronunciation: map['pronunciation'] ?? '',
      popularity: map['popularity'] ?? '',
      whyChoose: map['why_choose_this_name'] ?? map['whyChoose'] ?? '',
      gender: map['gender'] ?? 'unisex',
      isFavorite: map['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'meaning': meaning,
      'origin': origin,
      'pronunciation': pronunciation,
      'popularity': popularity,
      'whyChoose': whyChoose,
      'gender': gender,
      'isFavorite': isFavorite,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory BabyNameModel.fromEntity(BabyName entity) {
    return BabyNameModel(
      id: entity.id,
      name: entity.name,
      meaning: entity.meaning,
      origin: entity.origin,
      pronunciation: entity.pronunciation,
      popularity: entity.popularity,
      whyChoose: entity.whyChoose,
      gender: entity.gender,
      isFavorite: entity.isFavorite,
    );
  }
}
