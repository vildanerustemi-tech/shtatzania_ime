import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/mood_entry.dart';
import '../../../../theme/baby_theme.dart';

class MoodChartWidget extends StatelessWidget {
  final List<MoodEntry> entries;

  const MoodChartWidget({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();

    // Take last 7 entries and reverse to get chronological order
    final lastEntries = entries.take(7).toList().reversed.toList();

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: BabyTheme.premiumShadow,
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: lastEntries.asMap().entries.map((e) {
                return FlSpot(e.key.toDouble(), _getMoodValue(e.value.mood));
              }).toList(),
              isCurved: true,
              color: BabyTheme.primary,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: BabyTheme.primary.withOpacity(0.1),
              ),
            ),
          ],
          minY: 0,
          maxY: 5,
        ),
      ),
    );
  }

  double _getMoodValue(MoodType mood) {
    switch (mood) {
      case MoodType.happy: return 5;
      case MoodType.good: return 4;
      case MoodType.neutral: return 3;
      case MoodType.sad: return 2;
      case MoodType.anxious: return 1;
      case MoodType.overwhelmed: return 0;
    }
  }
}
