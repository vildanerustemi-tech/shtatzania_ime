class PregnancyResult {
  final int week;
  final int day;
  final DateTime dueDate;

  PregnancyResult({
    required this.week,
    required this.day,
    required this.dueDate,
  });
}

class PregnancyCalculator {
  static PregnancyResult calculate(DateTime lmpDate) {
    final now = DateTime.now();
    final difference = now.difference(lmpDate).inDays;

    // Pregnancy duration is usually 280 days (40 weeks) from LMP
    final dueDate = lmpDate.add(const Duration(days: 280));

    if (difference < 0) {
      return PregnancyResult(week: 1, day: 0, dueDate: dueDate);
    }

    int currentWeek = (difference / 7).floor() + 1;
    int currentDay = difference % 7;

    // Cap at 40 weeks for calculation purposes, or allow higher if needed
    if (currentWeek > 40) currentWeek = 40;

    return PregnancyResult(
      week: currentWeek,
      day: currentDay,
      dueDate: dueDate,
    );
  }
}
