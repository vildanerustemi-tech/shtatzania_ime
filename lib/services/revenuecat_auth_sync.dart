import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class RevenueCatAuthSync {
  RevenueCatAuthSync._();

  static StreamSubscription<User?>? _subscription;
  static Future<void> _pending = Future<void>.value();

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static void start() {
    if (!isSupported || _subscription != null) return;

    _subscription = FirebaseAuth.instance.authStateChanges().listen(
      (user) {
        _enqueue(user?.uid).catchError((Object error) {
          debugPrint('RevenueCat auth sync error: $error');
        });
      },
      onError: (Object error) {
        debugPrint('Firebase auth listener error: $error');
      },
    );
  }

  static Future<void> _enqueue(String? uid) {
    final operation = _pending
        .catchError((Object error) {
          debugPrint('RevenueCat previous sync error: $error');
        })
        .then((_) => _sync(uid));

    _pending = operation.catchError((Object error) {
      debugPrint('RevenueCat sync error: $error');
    });

    return operation;
  }

  static Future<void> ensureCurrentUser() async {
    if (!isSupported) {
      throw StateError('RevenueCat is available only on Android and iOS.');
    }

    start();

    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      throw StateError('Please sign in to use Premium.');
    }

    await _enqueue(uid);

    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Your account changed. Please try again.');
    }
  }

  static Future<void> _sync(String? uid) async {
    final auth = FirebaseAuth.instance;

    if (auth.currentUser?.uid != uid) return;

    if (uid == null) {
      final currentId = await Purchases.appUserID;

      if (auth.currentUser != null) return;

      if (!currentId.startsWith(r'$RCAnonymousID:')) {
        await Purchases.logOut();
      }
      return;
    }

    final currentId = await Purchases.appUserID;

    if (auth.currentUser?.uid != uid) return;

    if (currentId != uid) {
      await Purchases.logIn(uid);
    }

    if (auth.currentUser?.uid != uid) {
      throw StateError('Firebase account changed during RevenueCat sync.');
    }
  }
}
