import 'package:cloud_firestore/cloud_firestore.dart';

class SocialPost {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String? imageUrl;
  final String? videoUrl; 
  final String caption;
  final String type; // 'image', 'video', 'milestone'
  final int likesCount;
  final int commentsCount;
  final List<String> likedBy;
  final DateTime createdAt;
  final double trendScore;

  SocialPost({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    this.imageUrl,
    this.videoUrl,
    required this.caption,
    required this.type,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.likedBy = const [],
    required this.createdAt,
    this.trendScore = 0.0,
  });

  factory SocialPost.fromMap(Map<String, dynamic> map, String id) {
    return SocialPost(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? 'Mami',
      userPhotoUrl: map['userPhotoUrl'],
      imageUrl: map['imageUrl'],
      videoUrl: map['videoUrl'],
      caption: map['caption'] ?? '',
      type: map['type'] ?? 'image',
      likesCount: map['likesCount'] ?? 0,
      commentsCount: map['commentsCount'] ?? 0,
      likedBy: List<String>.from(map['likedBy'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      trendScore: (map['trendScore'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'caption': caption,
      'type': type,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'likedBy': likedBy,
      'createdAt': FieldValue.serverTimestamp(),
      'trendScore': trendScore,
    };
  }

  double calculateTrendScore() {
    final hoursSincePost = DateTime.now().difference(createdAt).inHours;
    return (likesCount * 2 + commentsCount * 3) / (hoursSincePost + 2);
  }
}

class SocialUser {
  final String uid;
  final String fullName;
  final String? photoUrl;
  final String? bio;
  final bool isPrivate;
  final int followersCount;
  final int followingCount;
  final bool isPremium;
  final bool isVerified;

  SocialUser({
    required this.uid,
    required this.fullName,
    this.photoUrl,
    this.bio,
    this.isPrivate = false,
    this.followersCount = 0,
    this.followingCount = 0,
    this.isPremium = false,
    this.isVerified = false,
  });

  factory SocialUser.fromMap(Map<String, dynamic> map) {
    return SocialUser(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? 'Përdorues',
      photoUrl: map['photoUrl'],
      bio: map['bio'],
      isPrivate: map['isPrivate'] ?? false,
      followersCount: map['followersCount'] ?? 0,
      followingCount: map['followingCount'] ?? 0,
      isPremium: map['isPremium'] ?? false,
      isVerified: map['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'photoUrl': photoUrl,
      'bio': bio,
      'isPrivate': isPrivate,
      'followersCount': followersCount,
      'followingCount': followingCount,
      'isPremium': isPremium,
      'isVerified': isVerified,
    };
  }
}

class SocialComment {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String text;
  final DateTime createdAt;

  SocialComment({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.text,
    required this.createdAt,
  });

  factory SocialComment.fromMap(Map<String, dynamic> map, String id) {
    return SocialComment(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? 'Mami',
      userPhotoUrl: map['userPhotoUrl'],
      text: map['text'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
