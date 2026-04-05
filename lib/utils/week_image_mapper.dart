class WeekImageMapper {
  static String getPregnancyImage(int week) {
    return 'assets/images/week_$week.png';
  }

  // Alias for compatibility if needed
  static String getFetusImage(int week) => getPregnancyImage(week);
}
