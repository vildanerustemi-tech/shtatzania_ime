import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';

class ForumSafetyService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  // --- Blocking Logic ---

  /// Returns a stream of blocked user IDs for the current user.
  Stream<List<String>> getBlockedUsersStream() {
    final user = _authService.currentUser;
    if (user == null) return Stream.value([]);

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('blockedUsers')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  /// Returns a list of blocked user IDs for the current user.
  Future<List<String>> getBlockedUsers() async {
    final user = _authService.currentUser;
    if (user == null) return [];

    final snapshot = await _db
        .collection('users')
        .doc(user.uid)
        .collection('blockedUsers')
        .get();
    
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  /// Checks if a specific user is blocked by the current user.
  Future<bool> isUserBlocked(String targetUserId) async {
    final user = _authService.currentUser;
    if (user == null) return false;

    final doc = await _db
        .collection('users')
        .doc(user.uid)
        .collection('blockedUsers')
        .doc(targetUserId)
        .get();
    
    return doc.exists;
  }

  /// Blocks a user by adding them to the blockedUsers sub-collection.
  Future<void> blockUser({
    required String blockedUserId,
    required String blockedUserName,
  }) async {
    final user = _authService.currentUser;
    if (user == null || user.uid == blockedUserId) return;

    await _db
        .collection('users')
        .doc(user.uid)
        .collection('blockedUsers')
        .doc(blockedUserId)
        .set({
      'blockedUserId': blockedUserId,
      'blockedUserName': blockedUserName,
      'blockedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Unblocks a user by removing them from the blockedUsers sub-collection.
  Future<void> unblockUser(String userIdToUnblock) async {
    final user = _authService.currentUser;
    if (user == null) return;

    await _db
        .collection('users')
        .doc(user.uid)
        .collection('blockedUsers')
        .doc(userIdToUnblock)
        .delete();
  }

  // --- Reporting Logic ---

  /// Reports a piece of content (post or comment).
  Future<void> reportContent({
    required String contentId,
    required String contentType, // 'post' or 'comment'
    required String reason,
    required String reportedUserId,
  }) async {
    final user = _authService.currentUser;
    if (user == null) return;

    await _db.collection('forum_reports').add({
      'reporterId': user.uid,
      'contentId': contentId,
      'contentType': contentType,
      'reason': reason,
      'reportedUserId': reportedUserId,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
  }

  // --- Consent Logic ---

  Future<bool> hasAcceptedConsent() async {
    final user = _authService.currentUser;
    if (user == null) return false;
    
    final doc = await _db.collection('users').doc(user.uid).get();
    return doc.exists && (doc.data()?['forumConsentAccepted'] ?? false);
  }

  Future<void> acceptConsent() async {
    final user = _authService.currentUser;
    if (user == null) return;

    await _db.collection('users').doc(user.uid).set({
      'forumConsentAccepted': true,
      'forumConsentDate': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
