class WeekImageMapper {
  static String getPregnancyImage(int week) {
    return 'assets/images/week_$week.png';
  }

  static String getFetusImage(int week) => getPregnancyImage(week);

  static String getFruitImage(int week) {
    return 'assets/fruits/week_$week.png';
  }
}
