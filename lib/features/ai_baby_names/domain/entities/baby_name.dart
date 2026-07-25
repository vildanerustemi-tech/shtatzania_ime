class BabyName {
  final String id;
  final String name;
  final String meaning;
  final String origin;
  final String pronunciation;
  final String popularity;
  final String whyChoose;
  final String gender; // 'boy', 'girl', 'unisex'
  final bool isFavorite;

  BabyName({
    required this.id,
    required this.name,
    required this.meaning,
    required this.origin,
    required this.pronunciation,
    required this.popularity,
    required this.whyChoose,
    required this.gender,
    this.isFavorite = false,
  });
}
