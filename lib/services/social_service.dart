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

  // --- POSTS ---

  Future<void> createPost({
    required String caption,
    required String type, 
    File? image,
    String? userId,
  }) async {
    final uid = userId ?? currentUserId;
    if (uid.isEmpty) return;

    String? imageUrl;
    String? videoUrl;

    if (image != null) {
      final ext = image.path.split('.').last;
      final fileName = 'social/$uid/${DateTime.now().millisecondsSinceEpoch}.$ext';
      final ref = _storage.ref().child(fileName);
      await ref.putFile(image);
      final downloadUrl = await ref.getDownloadURL();
      
      if (type == 'video') {
        videoUrl = downloadUrl;
      } else {
        imageUrl = downloadUrl;
      }
    }

    final userDoc = await _db.collection('users').doc(uid).get();
    final userData = userDoc.data() ?? {};

    final post = SocialPost(
      id: '', 
      userId: uid,
      userName: userData['fullName'] ?? 'Mami',
      userPhotoUrl: userData['photoUrl'],
      imageUrl: imageUrl,
      videoUrl: videoUrl,
      caption: caption,
      type: type,
      likesCount: 0,
      commentsCount: 0,
      likedBy: [],
      createdAt: DateTime.now(),
      trendScore: 0.0,
    );

    await _db.collection('posts').add(post.toMap());
  }

  Stream<List<SocialPost>> getPosts() {
    return _db.collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => SocialPost.fromMap(d.data(), d.id)).toList());
  }

  Stream<List<SocialPost>> getFeedPosts() {
    return getPosts();
  }

  Stream<List<SocialPost>> getTrendingPosts() {
    return _db.collection('posts')
        .orderBy('trendScore', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => SocialPost.fromMap(d.data(), d.id)).toList());
  }

  Stream<List<SocialPost>> getUserPosts(String uid) {
    return _db.collection('posts')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => SocialPost.fromMap(d.data(), d.id)).toList());
  }

  Future<void> deletePost(String postId) async {
    final doc = await _db.collection('posts').doc(postId).get();
    if (!doc.exists) return;
    
    final post = SocialPost.fromMap(doc.data()!, doc.id);

    await _db.collection('posts').doc(postId).delete();

    final mediaUrl = post.imageUrl ?? post.videoUrl;
    if (mediaUrl != null && mediaUrl.isNotEmpty) {
      try {
        await _storage.refFromURL(mediaUrl).delete();
      } catch (e) {}
    }
  }

  // --- LIKE SYSTEM ---

  Future<void> toggleLike(String postId, {bool? isCurrentlyLiked, String collection = 'posts'}) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;

    String activeCol = collection;
    DocumentReference postRef = _db.collection(activeCol).doc(postId);

    bool isLiked;
    if (isCurrentlyLiked != null) {
      isLiked = isCurrentlyLiked;
    } else {
      // Fallback: Check Firestore for state if not provided
      DocumentSnapshot postDoc = await postRef.get();
      if (!postDoc.exists && collection == 'posts') {
        postRef = _db.collection('baby_posts').doc(postId);
        postDoc = await postRef.get();
      }
      if (!postDoc.exists) return;
      
      final data = postDoc.data() as Map<String, dynamic>;
      final List<dynamic> likedBy = data['likedBy'] ?? [];
      isLiked = likedBy.contains(uid);
      activeCol = postRef.parent.id;
    }

    if (isLiked) {
      await removeLike(postId, collection: activeCol);
    } else {
      await addLike(postId, collection: activeCol);
    }
    
    _updateTrendScore(postId, collection: activeCol);
  }

  Future<void> addLike(String postId, {String collection = 'posts'}) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;

    final postRef = _db.collection(collection).doc(postId);
    final likeRef = postRef.collection('likes').doc(uid);

    final batch = _db.batch();
    
    // 1. Add to likedBy array and increment count on post document
    batch.update(postRef, {
      'likedBy': FieldValue.arrayUnion([uid]),
      'likesCount': FieldValue.increment(1),
    });
    
    // 2. Create the like record in subcollection
    batch.set(likeRef, {
      'userId': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    
    await batch.commit();
  }

  Future<void> removeLike(String postId, {String collection = 'posts'}) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;

    final postRef = _db.collection(collection).doc(postId);
    final likeRef = postRef.collection('likes').doc(uid);

    final batch = _db.batch();
    
    // 1. Remove from likedBy array and decrement count on post document
    batch.update(postRef, {
      'likedBy': FieldValue.arrayRemove([uid]),
      'likesCount': FieldValue.increment(-1),
    });
    
    // 2. Delete the like record from subcollection
    batch.delete(likeRef);
    
    await batch.commit();
  }

  // --- SAVED POSTS ---

  Future<void> toggleSavePost(SocialPost post) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;

    final savedRef = _db.collection('users').doc(uid).collection('saved_posts').doc(post.id);
    final doc = await savedRef.get();

    if (doc.exists) {
      await savedRef.delete();
    } else {
      await savedRef.set(post.toMap());
    }
  }

  Stream<bool> isPostSaved(String postId) {
    final uid = currentUserId;
    if (uid.isEmpty) return Stream.value(false);
    return _db.collection('users').doc(uid).collection('saved_posts').doc(postId).snapshots().map((doc) => doc.exists);
  }

  // --- COMMENTS ---

  Future<void> addComment(String postId, String text, {String collection = 'posts'}) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;

    final userDoc = await _db.collection('users').doc(uid).get();
    final userData = userDoc.data() ?? {};

    final comment = SocialComment(
      id: '',
      userId: uid,
      userName: userData['fullName'] ?? 'Mami',
      userPhotoUrl: userData['photoUrl'],
      text: text,
      createdAt: DateTime.now(),
    );

    String activeCol = collection;
    if (collection == 'posts') {
      final doc = await _db.collection('posts').doc(postId).get();
      if (!doc.exists) activeCol = 'baby_posts';
    }

    final postRef = _db.collection(activeCol).doc(postId);
    final commentRef = postRef.collection('comments').doc();

    final batch = _db.batch();
    batch.set(commentRef, comment.toMap());
    batch.update(postRef, {'commentsCount': FieldValue.increment(1)});
    
    await batch.commit();
  }

  Stream<List<SocialComment>> getComments(String postId, {String collection = 'posts'}) {
    return _db.collection(collection).doc(postId).collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => SocialComment.fromMap(d.data(), d.id)).toList());
  }

  // --- FOLLOW SYSTEM ---

  Future<void> followUser(String targetUid) async {
    final uid = currentUserId;
    if (uid.isEmpty || targetUid.isEmpty || uid == targetUid) return;

    final batch = _db.batch();
    
    batch.set(_db.collection('users').doc(uid).collection('following').doc(targetUid), {
      'uid': targetUid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    
    batch.set(_db.collection('users').doc(targetUid).collection('followers').doc(uid), {
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(_db.collection('users').doc(uid), {'followingCount': FieldValue.increment(1)});
    batch.update(_db.collection('users').doc(targetUid), {'followersCount': FieldValue.increment(1)});
    
    await batch.commit();
  }

  Future<void> unfollowUser(String targetUid) async {
    final uid = currentUserId;
    if (uid.isEmpty || targetUid.isEmpty) return;

    final batch = _db.batch();
    
    batch.delete(_db.collection('users').doc(uid).collection('following').doc(targetUid));
    batch.delete(_db.collection('users').doc(targetUid).collection('followers').doc(uid));

    batch.update(_db.collection('users').doc(uid), {'followingCount': FieldValue.increment(-1)});
    batch.update(_db.collection('users').doc(targetUid), {'followersCount': FieldValue.increment(-1)});
    
    await batch.commit();
  }

  Stream<bool> isFollowing(String targetUid) {
    final uid = currentUserId;
    if (uid.isEmpty) return Stream.value(false);
    return _db.collection('users').doc(uid).collection('following').doc(targetUid).snapshots().map((doc) => doc.exists);
  }

  Stream<int> getFollowersCount(String uid) {
    return _db.collection('users').doc(uid).collection('followers').snapshots().map((s) => s.docs.length);
  }

  Stream<int> getFollowingCount(String uid) {
    return _db.collection('users').doc(uid).collection('following').snapshots().map((s) => s.docs.length);
  }

  // --- SAFETY ---

  Future<void> reportPost(SocialPost post, String reason) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;

    await _db.collection('forum_reports').add({
      'reporterId': uid,
      'contentId': post.id,
      'contentType': 'social_post',
      'reason': reason,
      'reportedUserId': post.userId,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
  }

  Future<void> blockUser(String userIdToBlock, String userNameToBlock) async {
    final uid = currentUserId;
    if (uid.isEmpty || uid == userIdToBlock) return;

    await _db.collection('users').doc(uid).collection('blockedUsers').doc(userIdToBlock).set({
      'blockedUserId': userIdToBlock,
      'blockedUserName': userNameToBlock,
      'blockedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<String>> getBlockedUsersStream() {
    final uid = currentUserId;
    if (uid.isEmpty) return Stream.value([]);
    return _db.collection('users').doc(uid).collection('blockedUsers').snapshots().map((s) => s.docs.map((d) => d.id).toList());
  }

  // --- PROFILE ---

  Future<SocialUser?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return SocialUser.fromMap(doc.data()!);
  }

  Future<void> updateUserProfile(SocialUser user) async {
    await _db.collection('users').doc(user.uid).update(user.toMap());
  }

  // --- ENGINE ---

  Future<void> _updateTrendScore(String postId, {String collection = 'posts'}) async {
    final doc = await _db.collection(collection).doc(postId).get();
    if (!doc.exists) return;
    final post = SocialPost.fromMap(doc.data()!, doc.id);
    await _db.collection(collection).doc(postId).set({
      'trendScore': post.calculateTrendScore(),
    }, SetOptions(merge: true));
  }
}
