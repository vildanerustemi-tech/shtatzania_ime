import 'package:flutter/material.dart';
import '../models/week_data.dart';

class PregnancyContentLocalizer {
  static String getBabyDevelopment(BuildContext context, WeekData data) {
    return data.getBabyDevelopment(context);
  }

  static String getFullText(BuildContext context, WeekData data) {
    return data.getFullText(context);
  }

  static String getMotherChanges(BuildContext context, WeekData data) {
    return data.getMotherChanges(context);
  }

  static String getTip(BuildContext context, WeekData data) {
    return data.getTip(context);
  }

  static String getBabySize(BuildContext context, WeekData data) {
    return data.getBabySize(context);
  }
}
