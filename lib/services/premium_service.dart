import 'package:flutter/services.dart';
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'premium_feature_catalog.dart';
import 'revenuecat_auth_sync.dart';

class PremiumService {
  static final PremiumService _instance = PremiumService._internal();

  factory PremiumService() => _instance;

  PremiumService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> _ensureIdentity() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      throw StateError('Purchases are supported only on Android and iOS.');
    }

    final uid = _auth.currentUser?.uid;

    if (uid == null) {
      throw StateError('Please sign in before using Premium.');
    }

    await RevenueCatAuthSync.ensureCurrentUser();

    if (_auth.currentUser?.uid != uid) {
      throw StateError('Your account changed. Please try again.');
    }
  }

  bool _hasPremium(CustomerInfo info) {
    if (kDebugMode) {
      debugPrint('========== REVENUECAT DIAGNOSTICS ==========');
      debugPrint('RC User ID: ${info.originalAppUserId}');
      debugPrint(
        'Active Entitlements: ${info.entitlements.active.keys.toList()}',
      );
      debugPrint('All Entitlements: ${info.entitlements.all.keys.toList()}');
      debugPrint('Active Subscriptions: ${info.activeSubscriptions}');
      debugPrint('============================================');
    }

    return info.entitlements.active.containsKey(
      PremiumFeatureCatalog.entitlementId,
    );
  }

  Future<bool> getPremiumStatus() async {
    if (_auth.currentUser == null) return false;

    try {
      await _ensureIdentity();

      final uid = _auth.currentUser?.uid;
      final info = await Purchases.getCustomerInfo();
      if (kDebugMode) {
        final rcId = await Purchases.appUserID;
        debugPrint('RC Current User ID: $rcId');
        debugPrint(
          'Firebase UID matches RC: ${_auth.currentUser?.uid == rcId}',
        );
      }

      if (uid == null || _auth.currentUser?.uid != uid) {
        return false;
      }

      return _hasPremium(info);
    } catch (error) {
      debugPrint('Premium status error: $error');
      return false;
    }
  }

  Stream<bool> watchPremiumStatus() async* {
    yield await getPremiumStatus();
  }

  Future<Package> getMonthlyPackage() async {
    await _ensureIdentity();

    try {
      final offerings = await Purchases.getOfferings();
      debugPrint('RevenueCat: Loading offerings...');

      final offering = offerings.current;

      if (offering == null) {
        debugPrint(
          'RevenueCat Error: No current offering. Available: ${offerings.all.keys}',
        );
        throw StateError(
          'No active RevenueCat offering was found. Please check RevenueCat dashboard.',
        );
      }

      debugPrint('RevenueCat: Current offering: ${offering.identifier}');

      // Try to get standard monthly package first ($rc_monthly)
      final monthlyPackage = offering.monthly;
      if (monthlyPackage != null) {
        debugPrint(
          'RevenueCat: Found standard monthly package: ${monthlyPackage.storeProduct.identifier}',
        );
        return monthlyPackage;
      }

      // Fallback: search by package identifier or product identifier
      for (final package in offering.availablePackages) {
        debugPrint(
          'RevenueCat: Inspecting package: ${package.identifier} (Product: ${package.storeProduct.identifier}, Type: ${package.packageType})',
        );
        if (package.packageType == PackageType.monthly ||
            package.identifier == PremiumFeatureCatalog.monthlyPackageId ||
            package.storeProduct.identifier.contains(
              PremiumFeatureCatalog.googlePlayProductId,
            )) {
          debugPrint(
            'RevenueCat: Found matching package: ${package.identifier}',
          );
          return package;
        }
      }

      throw StateError(
        'Monthly subscription package was not found in the "${offering.identifier}" offering.',
      );
    } catch (e) {
      debugPrint('RevenueCat getMonthlyPackage Error: $e');
      rethrow;
    }
  }

  Future<void> purchasePremium() async {
    await _ensureIdentity();

    final uid = _auth.currentUser?.uid;
    final package = await getMonthlyPackage();

    if (_auth.currentUser?.uid != uid) {
      throw StateError('Your account changed. Please try again.');
    }

    debugPrint(
      'RevenueCat: Starting purchase for ${package.storeProduct.identifier}',
    );

    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));

      if (_auth.currentUser?.uid != uid) {
        throw StateError('Your account changed during purchase.');
      }

      if (!_hasPremium(result.customerInfo)) {
        throw StateError(
          'Purchase completed but Premium entitlement is not active. Please ensure entitlement ID in RevenueCat matches: ${PremiumFeatureCatalog.entitlementId}',
        );
      }
    } on PlatformException catch (e) {
      debugPrint(
        'RevenueCat Purchase PlatformException: ${e.code} - ${e.message}',
      );
      if (e.code == 'PURCHASE_CANCELLED') {
        throw 'Purchase was cancelled.';
      }
      rethrow;
    }
  }

  Future<bool> restorePurchases() async {
    await _ensureIdentity();

    final uid = _auth.currentUser?.uid;
    debugPrint('RevenueCat: Restoring purchases for $uid');

    final info = await Purchases.restorePurchases();

    if (_auth.currentUser?.uid != uid) {
      throw StateError('Your account changed during restore.');
    }

    return _hasPremium(info);
  }
}
