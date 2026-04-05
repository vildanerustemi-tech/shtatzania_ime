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
  });

  factory ForumPost.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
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
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
