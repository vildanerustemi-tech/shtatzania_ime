import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PremiumService {
  static final PremiumService _instance = PremiumService._internal();
  factory PremiumService() => _instance;
  PremiumService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<bool> watchPremiumStatus() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(false);
    return _db.collection('users').doc(user.uid).snapshots().map((doc) {
      if (!doc.exists) return false;
      return (doc.data() as Map<String, dynamic>?)?['isPremium'] ?? false;
    });
  }

  Future<void> purchasePremium() async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    // In a real app, integrate RevenueCat or In-App Purchases here.
    // For this implementation, we directly update Firestore.
    await _db.collection('users').doc(user.uid).update({
      'isPremium': true,
    });
  }
}
