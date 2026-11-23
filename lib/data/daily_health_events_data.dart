import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class DailyHealthEventsData {
  static Map<String, String> getEventLocalized(BuildContext context, String date) {
    final l10n = AppLocalizations.of(context)!;

    // Fallback nëse data nuk ekziston në hartën tonë
    final String targetDate = events.containsKey(date) ? date : "01-01";
    final eventKeys = events[targetDate]!;

    return {
      "title": _translate(l10n, eventKeys["title"]!),
      "description": _translate(l10n, eventKeys["description"]!),
      "content": _translate(l10n, eventKeys["content"]!),
      "category": _translateCategory(l10n, eventKeys["category"]!),
    };
  }

  static String _translate(AppLocalizations l10n, String key) {
    switch (key) {
      case "event0101Title": return l10n.event0101Title;
      case "event0101Desc": return l10n.event0101Desc;
      case "event0101Content": return l10n.event0101Content;
      case "event0522Title": return l10n.event0522Title;
      case "event0522Desc": return l10n.event0522Desc;
      case "event0522Content": return l10n.event0522Content;
      case "event0523Title": return l10n.event0523Title;
      case "event0523Desc": return l10n.event0523Desc;
      case "event0523Content": return l10n.event0523Content;
      case "event0524Title": return l10n.event0524Title;
      case "event0524Desc": return l10n.event0524Desc;
      case "event0524Content": return l10n.event0524Content;
      case "event1231Title": return l10n.event1231Title;
      case "event1231Desc": return l10n.event1231Desc;
      case "event1231Content": return l10n.event1231Content;
      default: return "";
    }
  }

  static String _translateCategory(AppLocalizations l10n, String category) {
    switch (category) {
      case "nutrition": return l10n.nutrition;
      case "physicalActivity": return l10n.physicalActivity;
      case "clinicalCare": return l10n.clinicalCare;
      case "mentalHealth": return l10n.mentalHealth;
      case "lifestyle": return l10n.lifestyle;
      default: return category;
    }
  }

  static const Map<String, Map<String, String>> events = {
    "01-01": {
      "title": "event0101Title",
      "description": "event0101Desc",
      "content": "event0101Content",
      "category": "lifestyle"
    },
    "05-22": {
      "title": "event0522Title",
      "description": "event0522Desc",
      "content": "event0522Content",
      "category": "nutrition"
    },
    "05-23": {
      "title": "event0523Title",
      "description": "event0523Desc",
      "content": "event0523Content",
      "category": "physicalActivity"
    },
    "05-24": {
      "title": "event0524Title",
      "description": "event0524Desc",
      "content": "event0524Content",
      "category": "clinicalCare"
    },
    "12-31": {
      "title": "event1231Title",
      "description": "event1231Desc",
      "content": "event1231Content",
      "category": "mentalHealth"
    },
  };
}
