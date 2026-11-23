import 'package:cloud_firestore/cloud_firestore.dart';

class ForumPost {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String title;
  final String content;
  final String category;
  final int likes;
  final int commentCount;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String language;
  final List<String> likedBy;
  final List<String> mentions;
  final String? imageUrl;

  ForumPost({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.title,
    required this.content,
    required this.category,
    required this.likes,
    required this.commentCount,
    required this.createdAt,
    this.updatedAt,
    this.language = 'sq',
    this.likedBy = const [],
    this.mentions = const [],
    this.imageUrl,
  });

  factory ForumPost.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    DateTime date;
    dynamic rawCreatedAt = data['createdAt'];

    if (rawCreatedAt is Timestamp) {
      date = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      date = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    } else if (rawCreatedAt is int) {
      date = DateTime.fromMillisecondsSinceEpoch(rawCreatedAt);
    } else {
      date = DateTime.now();
    }

    return ForumPost(
      id: doc.id,
      userId: data['userId'] ?? data['authorId'] ?? '',
      userName: data['userName'] ?? data['authorName'] ?? 'Përdorues',
      userPhotoUrl: data['userPhotoUrl'] ?? data['authorImageUrl'],
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      category: data['category'] ?? 'Të gjitha',
      likes: data['likes'] ?? 0,
      commentCount: data['commentCount'] ?? 0,
      createdAt: date,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      language: data['language'] ?? 'sq',
      likedBy: List<String>.from(data['likedBy'] ?? []),
      mentions: List<String>.from(data['mentions'] ?? []),
      imageUrl: data['imageUrl'],
    );
  }
}
