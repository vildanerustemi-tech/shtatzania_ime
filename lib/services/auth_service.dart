import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up
  Future<UserCredential?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update Firebase User Profile
      await userCredential.user!.updateDisplayName(name);

      // Create user document in Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'fullName': name,
        'email': email,
        'photoUrl': null,
        'createdAt': FieldValue.serverTimestamp(),
        'lastActive': FieldValue.serverTimestamp(),
        'currentWeek': 1,
        'dueDate': null,
      }, SetOptions(merge: true));

      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // Update display name - Unified to use 'fullName'
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updateDisplayName(name);
      await _firestore.collection('users').doc(user.uid).set({
        'fullName': name,
        'lastActive': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  // Update profile image
  Future<String> updateProfileImage(File imageFile) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Përdoruesi nuk është i kyçur');

    try {
      // Upload to Firebase Storage
      final ref = _storage.ref().child('profile_images').child('${user.uid}.jpg');
      await ref.putFile(imageFile);
      
      // Get download URL
      final downloadUrl = await ref.getDownloadURL();
      
      // Update Auth Profile
      await user.updatePhotoURL(downloadUrl);
      
      // Update Firestore User Document
      await _firestore.collection('users').doc(user.uid).set({
        'photoUrl': downloadUrl,
        'lastActive': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  // Login
  Future<UserCredential?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final user = userCredential.user;
      if (user != null) {
        // Check if document exists and recreate if missing
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'email': user.email,
            'fullName': user.displayName ?? 'Përdorues',
            'photoUrl': user.photoURL,
            'createdAt': FieldValue.serverTimestamp(),
            'lastActive': FieldValue.serverTimestamp(),
            'currentWeek': 1,
            'dueDate': null,
          }, SetOptions(merge: true));
        } else {
          // Update last active
          await _firestore.collection('users').doc(user.uid).set({
            'lastActive': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      }
      
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // Forgot Password
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }

  // Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
