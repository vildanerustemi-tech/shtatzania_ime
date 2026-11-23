import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../../services/premium_feature_catalog.dart';
import '../../services/revenuecat_auth_sync.dart';

class RevenueCatPaywallScreen extends StatefulWidget {
  const RevenueCatPaywallScreen({super.key});

  @override
  State<RevenueCatPaywallScreen> createState() =>
      _RevenueCatPaywallScreenState();
}

class _RevenueCatPaywallScreenState extends State<RevenueCatPaywallScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_started) return;
    _started = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (Localizations.localeOf(context).languageCode != 'en') {
        Navigator.of(context).pop(false);
        return;
      }

      _openPaywall();
    });
  }

  Future<void> _openPaywall() async {
    debugPrint('RC PAYWALL: Opening');

    try {
      // Ensure the user identity is synchronized before showing the paywall.
      // This throws if the user is not signed in or sync fails.
      await RevenueCatAuthSync.ensureCurrentUser();

      // Show the RevenueCat Paywall UI.
      final result = await RevenueCatUI.presentPaywall();

      debugPrint('RC PAYWALL: Result = $result');

      if (!mounted) return;

      // Force a refresh of customer info to verify the purchase or restore.
      await Purchases.invalidateCustomerInfoCache();
      final info = await Purchases.getCustomerInfo();

      if (!mounted) return;

      // Verify if the user has the required entitlement.
      final isPremium = info.entitlements.active.containsKey(
        PremiumFeatureCatalog.entitlementId,
      );

      debugPrint(
        'RC PAYWALL: Active entitlements = '
        '${info.entitlements.active.keys.toList()}',
      );

      debugPrint('RC PAYWALL: Premium = $isPremium');

      if (result == PaywallResult.restored && !isPremium) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Restore Purchases'),
            content: const Text(
              'Restore completed, but no active Premium entitlement '
              'was found for this account.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop(isPremium);
    } catch (error) {
      debugPrint('RC PAYWALL ERROR: $error');

      if (!mounted) return;

      // User-friendly message that doesn't expose technical details.
      String message = 'Unable to verify Premium. Please try again.';
      final errStr = error.toString();
      if (errStr.contains('sign in')) {
        message = 'Please sign in to your account to access Premium features.';
      } else if (errStr.contains('available only on Android and iOS')) {
        message = 'Premium features are available on Android and iOS devices.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );

      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
