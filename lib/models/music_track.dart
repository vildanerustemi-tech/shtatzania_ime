enum MusicCategory { lullaby, sleep, nature, piano }

class MusicTrack {
  final String id;
  final String title;
  final String subtitle;
  final MusicCategory category;
  final String url;
  final bool isAsset;
  final String? imageUrl;

  const MusicTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.url,
    this.isAsset = true,
    this.imageUrl,
  });
}
