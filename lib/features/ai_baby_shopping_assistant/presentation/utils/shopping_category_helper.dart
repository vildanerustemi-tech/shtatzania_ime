import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class ShoppingCategoryHelper {
  static const List<String> stableCategories = [
    'Newborn',
    '0-3 months',
    '3-6 months',
    'Hospital bag',
    'Food',
    'Cosmetics'
  ];

  static String localizeCategory(String category, AppLocalizations l10n) {
    final stable = getStableCategory(category);
    switch (stable) {
      case 'Newborn':
        return l10n.shoppingCategoryNewborn;
      case '0-3 months':
        return l10n.shoppingCategory0to3Months;
      case '3-6 months':
        return l10n.shoppingCategory3to6Months;
      case 'Hospital bag':
        return l10n.shoppingCategoryHospitalBag;
      case 'Food':
        return l10n.shoppingCategoryFood;
      case 'Cosmetics':
        return l10n.shoppingCategoryCosmetics;
      default:
        return category;
    }
  }

  static String getStableCategory(String category) {
    switch (category) {
      case 'Të sapolindur':
      case 'Newborn':
        return 'Newborn';
      case '0-3 muaj':
      case '0-3 months':
        return '0-3 months';
      case '3-6 muaj':
      case '3-6 months':
        return '3-6 months';
      case 'Çanta e spitalit':
      case 'Hospital bag':
        return 'Hospital bag';
      case 'Ushqim':
      case 'Food':
        return 'Food';
      case 'Kozmetikë':
      case 'Cosmetics':
        return 'Cosmetics';
      default:
        return category;
    }
  }
}
