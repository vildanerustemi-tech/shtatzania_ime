import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class BabyUtils {
  static String calculateAge(DateTime birthDate, AppLocalizations l10n) {
    final now = DateTime.now();

    // Safety check for future dates
    if (birthDate.isAfter(now)) return '';

    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    int days = now.day - birthDate.day;

    if (days < 0) {
      months -= 1;
      final prevMonth = DateTime(now.year, now.month, 0);
      days += prevMonth.day;
    }

    if (months < 0) {
      years -= 1;
      months += 12;
    }

    if (years > 0) {
      return l10n.ageYearsMonths(years, months);
    } else if (months > 0) {
      return l10n.ageMonthsDays(months, days);
    } else {
      // Return 1 day if it's the same day (or handle 0 days)
      return l10n.ageDays(days <= 0 ? 1 : days);
    }
  }
}
