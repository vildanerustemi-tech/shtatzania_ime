/// Central catalog for the planned English-language Premium AI features.
/// This file is metadata only. It does NOT grant or enforce access.
enum PremiumFeature {
  babyNames,
  babyShopping,
  moodTracker,
  nutritionCoach,
  pregnancyScan,
  hospitalBag,
  dailyCoach,
  pregnancyJourney,
  memoryBook,
}

class PremiumFeatureCatalog {
  PremiumFeatureCatalog._();

  /// Entitlement ID defined in RevenueCat Dashboard.
  /// Must match "Entitlement ID" exactly.
  static const String entitlementId = 'shtatzania_ime_pro';

  /// Package identifier for the monthly subscription in RevenueCat.
  /// Standard RevenueCat monthly package ID is '$rc_monthly'.
  static const String monthlyPackageId = '\$rc_monthly';

  /// Google Play Subscription ID (Product ID).
  /// Base identifier from the Play Console.
  static const String googlePlayProductId = 'shtatzania_premium_monthly';

  static const Map<PremiumFeature, String> englishNames = {
    PremiumFeature.babyNames: 'AI Baby Names',
    PremiumFeature.babyShopping: 'AI Baby Shopping Assistant',
    PremiumFeature.moodTracker: 'AI Mood Tracker',
    PremiumFeature.nutritionCoach: 'AI Nutrition Coach',
    PremiumFeature.pregnancyScan: 'AI Pregnancy Scan',
    PremiumFeature.hospitalBag: 'Hospital Bag AI',
    PremiumFeature.dailyCoach: 'AI Daily Coach',
    PremiumFeature.pregnancyJourney: 'AI Pregnancy Journey',
    PremiumFeature.memoryBook: 'AI Memory Book',
  };

  /// UI policy only. Server-side authorization must be added before launch.
  static bool requiresPremiumInLanguage(
    PremiumFeature feature,
    String languageCode,
  ) =>
      languageCode == 'en' && englishNames.containsKey(feature);
}
