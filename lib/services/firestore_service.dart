import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Generic method to add data to any collection
  Future<void> addData(String collection, Map<String, dynamic> data) async {
    await _db.collection(collection).add(data);
  }

  // Generic method to get data from a collection
  Stream<QuerySnapshot> getCollectionStream(String collection) {
    return _db.collection(collection).snapshots();
  }

  // User Specific Data Streams
  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  // AI Chat History
  Future<void> saveAIChatMessage({
    required String userId,
    required String role,
    required String text,
  }) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('ai_chats')
        .add({
      'role': role,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getAIChatHistory(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('ai_chats')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  Future<void> clearAIChatHistory(String userId) async {
    final snapshots = await _db
        .collection('users')
        .doc(userId)
        .collection('ai_chats')
        .get();
    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }
  }

  // Update User LMP - FIXED: Now saves dueDate and currentWeek
  Future<void> updateUserLMP(String userId, DateTime lmpDate, DateTime dueDate, int currentWeek) async {
    await _db.collection('users').doc(userId).set({
      'lmpDate': Timestamp.fromDate(lmpDate),
      'dueDate': DateFormat('dd/MM/yyyy').format(dueDate),
      'currentWeek': currentWeek,
      'lastActive': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Forum methods
  Future<void> createPost({
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String title,
    required String content,
    required String category,
  }) async {
    await _db.collection('forum_posts').add({
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'title': title,
      'content': content,
      'category': category,
      'likes': 0,
      'commentCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePost(String postId, String title, String content) async {
    await _db.collection('forum_posts').doc(postId).set({
      'title': title,
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deletePost(String postId) async {
    await _db.collection('forum_posts').doc(postId).delete();
    // Also delete associated comments
    final comments = await _db.collection('forum_comments').where('postId', isEqualTo: postId).get();
    for (var doc in comments.docs) {
      await doc.reference.delete();
    }
  }

  Future<void> addComment({
    required String postId,
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String content,
  }) async {
    await _db.collection('forum_comments').add({
      'postId': postId,
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'content': content,
      'createdAt': FieldValue.serverTimestamp(),
    });
    
    final postRef = _db.collection('forum_posts').doc(postId);
    await postRef.set({
      'commentCount': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  Future<void> updateComment(String commentId, String content) async {
    await _db.collection('forum_comments').doc(commentId).set({
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteComment(String postId, String commentId) async {
    await _db.collection('forum_comments').doc(commentId).delete();
    
    final postRef = _db.collection('forum_posts').doc(postId);
    await postRef.set({
      'commentCount': FieldValue.increment(-1),
    }, SetOptions(merge: true));
  }

  // Favorites
  Future<void> toggleFavorite(String userId, String itemId, Map<String, dynamic> itemData) async {
    final userRef = _db.collection('users').doc(userId);
    await userRef.set({'lastActive': FieldValue.serverTimestamp()}, SetOptions(merge: true));

    final docRef = userRef.collection('favorites').doc(itemId);
    final doc = await docRef.get();
    if (doc.exists) {
      await docRef.delete();
    } else {
      await docRef.set({
        ...itemData,
        'savedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  // Tracking Methods
  Stream<QuerySnapshot> getTrackingStream(String userId, String subcollection) {
    return _db
        .collection('users')
        .doc(userId)
        .collection(subcollection)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> deleteTrackingEntry(String userId, String subcollection, String docId) async {
    await _db.collection('users').doc(userId).collection(subcollection).doc(docId).delete();
  }

  Future<void> _addToUserSubcollection(String userId, String subcollection, Map<String, dynamic> data) async {
    final userRef = _db.collection('users').doc(userId);
    await userRef.set({'lastActive': FieldValue.serverTimestamp()}, SetOptions(merge: true));

    await userRef.collection(subcollection).add({
      ...data,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addWeightLog(String userId, double weight) => 
      _addToUserSubcollection(userId, 'weight_logs', {'value': weight});

  Future<void> addGlucoseLog(String userId, double value, String unit) => 
      _addToUserSubcollection(userId, 'glucose_logs', {'value': value, 'unit': unit});

  Future<void> addBloodPressureLog(String userId, int systolic, int diastolic) => 
      _addToUserSubcollection(userId, 'blood_pressure_logs', {'systolic': systolic, 'diastolic': diastolic});

  Future<void> addPregnancyPhoto(String userId, String imageUrl, String note, int week) => 
      _addToUserSubcollection(userId, 'pregnancy_photos', {
        'imageUrl': imageUrl, 
        'note': note,
        'week': week,
      });

  Future<void> addMedicationReminder(String userId, Map<String, dynamic> reminder) => 
      _addToUserSubcollection(userId, 'medication_reminders', reminder);

  Future<void> addAppointmentReminder(String userId, Map<String, dynamic> appointment) => 
      _addToUserSubcollection(userId, 'appointment_reminders', appointment);
}
