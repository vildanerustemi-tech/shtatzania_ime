import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class BabySizeData {
  static String getBabySizeName(BuildContext context, int week) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return '';

    switch (week) {
      case 1: return l10n.size1;
      case 2: return l10n.size2;
      case 3: return l10n.size3;
      case 4: return l10n.size4;
      case 5: return l10n.size5;
      case 6: return l10n.size6;
      case 7: return l10n.size7;
      case 8: return l10n.size8;
      case 9: return l10n.size9;
      case 10: return l10n.size10;
      case 11: return l10n.size11;
      case 12: return l10n.size12;
      case 13: return l10n.size13;
      case 14: return l10n.size14;
      case 15: return l10n.size15;
      case 16: return l10n.size16;
      case 17: return l10n.size17;
      case 18: return l10n.size18;
      case 19: return l10n.size19;
      case 20: return l10n.size20;
      case 21: return l10n.size21;
      case 22: return l10n.size22;
      case 23: return l10n.size23;
      case 24: return l10n.size24;
      case 25: return l10n.size25;
      case 26: return l10n.size26;
      case 27: return l10n.size27;
      case 28: return l10n.size28;
      case 29: return l10n.size29;
      case 30: return l10n.size30;
      case 31: return l10n.size31;
      case 32: return l10n.size32;
      case 33: return l10n.size33;
      case 34: return l10n.size34;
      case 35: return l10n.size35;
      case 36: return l10n.size36;
      case 37: return l10n.size37;
      case 38: return l10n.size38;
      case 39: return l10n.size39;
      case 40: return l10n.size40;
      default: return '';
    }
  }
}
