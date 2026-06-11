import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shtatzania_ime_new/models/social_models.dart';

class SocialService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  String get currentUserId => _auth.currentUser?.uid ?? '';

  // FEED LOGIC
  Stream<List<SocialPost>> getFeedPosts() {
    return _db.collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => SocialPost.fromMap(d.data(), d.id)).toList());
  }

  Stream<List<SocialPost>> getTrendingPosts() {
    return _db.collection('posts')
        .orderBy('trendScore', descending: true)
        .limit(20)
        .snapshots()
        .map((s) => s.docs.map((d) => SocialPost.fromMap(d.data(), d.id)).toList());
  }

  // ENGAGEMENT
  Future<void> toggleLike(String postId, List<String> currentLikes) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;
    final isLiked = currentLikes.contains(uid);
    final postRef = _db.collection('posts').doc(postId);

    if (isLiked) {
      await postRef.update({
        'likedBy': FieldValue.arrayRemove([uid]),
        'likesCount': FieldValue.increment(-1),
      });
    } else {
      await postRef.update({
        'likedBy': FieldValue.arrayUnion([uid]),
        'likesCount': FieldValue.increment(1),
      });
    }
    _updateTrendScore(postId);
  }

  Future<void> addComment(String postId, String text) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;
    final userDoc = await _db.collection('users').doc(uid).get();
    final userData = userDoc.data() as Map<String, dynamic>;

    final comment = SocialComment(
      id: '',
      userId: uid,
      userName: userData['fullName'] ?? 'Mami',
      userPhotoUrl: userData['photoUrl'],
      text: text,
      createdAt: DateTime.now(),
    );

    await _db.collection('posts').doc(postId).collection('comments').add(comment.toMap());
    await _db.collection('posts').doc(postId).update({
      'commentsCount': FieldValue.increment(1),
    });
    _updateTrendScore(postId);
  }

  Stream<List<SocialComment>> getComments(String postId) {
    return _db.collection('posts').doc(postId).collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((s) => s.docs.map((d) => SocialComment.fromMap(d.data(), d.id)).toList());
  }

  // FOLLOW SYSTEM
  Future<void> followUser(String targetUid) async {
    final uid = currentUserId;
    if (uid.isEmpty || uid == targetUid) return;
    final batch = _db.batch();
    
    batch.set(_db.collection('users').doc(uid).collection('following').doc(targetUid), {'at': FieldValue.serverTimestamp()});
    batch.set(_db.collection('users').doc(targetUid).collection('followers').doc(uid), {'at': FieldValue.serverTimestamp()});
    
    batch.update(_db.collection('users').doc(uid), {'followingCount': FieldValue.increment(1)});
    batch.update(_db.collection('users').doc(targetUid), {'followersCount': FieldValue.increment(1)});
    
    await batch.commit();
  }

  Future<void> unfollowUser(String targetUid) async {
    final uid = currentUserId;
    if (uid.isEmpty || uid == targetUid) return;
    final batch = _db.batch();
    
    batch.delete(_db.collection('users').doc(uid).collection('following').doc(targetUid));
    batch.delete(_db.collection('users').doc(targetUid).collection('followers').doc(uid));
    
    batch.update(_db.collection('users').doc(uid), {'followingCount': FieldValue.increment(-1)});
    batch.update(_db.collection('users').doc(targetUid), {'followersCount': FieldValue.increment(-1)});
    
    await batch.commit();
  }

  // TRENDING ENGINE
  Future<void> _updateTrendScore(String postId) async {
    final postRef = _db.collection('posts').doc(postId);
    final doc = await postRef.get();
    if (!doc.exists) return;
    final post = SocialPost.fromMap(doc.data()!, doc.id);
    await postRef.update({'trendScore': post.calculateTrendScore()});
  }

  // CREATE CONTENT
  Future<void> createPost({required String caption, File? image, File? video, required String type}) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;
    String? imageUrl;
    String? videoUrl;

    if (image != null) {
      final ref = _storage.ref().child('social/$uid/img_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(image);
      imageUrl = await ref.getDownloadURL();
    }
    if (video != null) {
      final ref = _storage.ref().child('social/$uid/vid_${DateTime.now().millisecondsSinceEpoch}.mp4');
      await ref.putFile(video);
      videoUrl = await ref.getDownloadURL();
    }

    final userDoc = await _db.collection('users').doc(uid).get();
    final userData = userDoc.data() as Map<String, dynamic>;

    final post = SocialPost(
      id: '',
      userId: uid,
      userName: userData['fullName'] ?? 'Mami',
      userPhotoUrl: userData['photoUrl'],
      caption: caption,
      type: type,
      imageUrl: imageUrl,
      videoUrl: videoUrl,
      createdAt: DateTime.now(),
    );

    await _db.collection('posts').add(post.toMap());
  }
}
