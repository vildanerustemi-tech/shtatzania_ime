import 'package:cloud_firestore/cloud_firestore.dart';

class ForumComment {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String content;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String language;
  final List<String> mentions;
  final String? imageUrl;

  ForumComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.content,
    required this.createdAt,
    this.updatedAt,
    this.language = 'sq',
    this.mentions = const [],
    this.imageUrl,
  });

  factory ForumComment.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ForumComment(
      id: doc.id,
      postId: data['postId'] ?? '',
      userId: data['userId'] ?? data['authorId'] ?? '',
      userName: data['userName'] ?? data['authorName'] ?? 'Përdorues',
      userPhotoUrl: data['userPhotoUrl'] ?? data['authorImageUrl'],
      content: data['content'] ?? data['comment'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      language: data['language'] ?? 'sq',
      mentions: List<String>.from(data['mentions'] ?? []),
      imageUrl: data['imageUrl'],
    );
  }
}
