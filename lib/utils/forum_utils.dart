import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class ForumUtils {
  static List<String> getInternalCategories() => [
    'Simptomat',
    'Ushqimi',
    'Takimet',
    'Lëvizjet e bebes',
    'Përgatitja për lindje',
    'Mbështetje'
  ];

  static String getLocalizedCategory(AppLocalizations l10n, String internalCategory) {
    switch (internalCategory) {
      case 'Simptomat':
        return l10n.forumCategorySymptoms;
      case 'Ushqimi':
        return l10n.forumCategoryFood;
      case 'Takimet':
        return l10n.forumCategoryMeetings;
      case 'Lëvizjet e bebes':
        return l10n.forumCategoryBabyMovements;
      case 'Përgatitja për lindje':
        return l10n.forumCategoryPreparation;
      case 'Mbështetje':
        return l10n.forumCategorySupport;
      case 'Të gjitha':
        return l10n.forumCategoryAll;
      default:
        return internalCategory;
    }
  }
}
