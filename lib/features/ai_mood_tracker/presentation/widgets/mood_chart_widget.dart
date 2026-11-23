import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../../domain/entities/mood_entry.dart';

class MoodChartWidget extends StatelessWidget {
  final List<MoodEntry> entries;

  const MoodChartWidget({super.key, required this.entries});

  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kWhite = Colors.white;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (entries.isEmpty) return const SizedBox.shrink();

    // Take last 7 entries and reverse to get chronological order
    final lastEntries = entries.take(7).toList().reversed.toList();

    return Container(
      height: 240,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 24, 24, 16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: kPrimary.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.show_chart_rounded, color: kPrimary, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.moodYourProgress.toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: kPrimary, letterSpacing: 1.2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.black.withOpacity(0.03),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index >= 0 && index < lastEntries.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              DateFormat('E', Localizations.localeOf(context).languageCode).format(lastEntries[index].createdAt),
                              style: TextStyle(
                                color: Colors.grey.shade400,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        String emoji = '';
                        switch (value.toInt()) {
                          case 5:
                            emoji = '😊';
                            break;
                          case 3:
                            emoji = '😐';
                            break;
                          case 1:
                            emoji = '😫';
                            break;
                        }
                        return Text(emoji, style: const TextStyle(fontSize: 14));
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (lastEntries.length - 1).toDouble(),
                minY: 0,
                maxY: 5.5,
                lineBarsData: [
                  LineChartBarData(
                    spots: lastEntries.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), _getMoodValue(e.value.mood));
                    }).toList(),
                    isCurved: true,
                    gradient: const LinearGradient(
                      colors: [kPrimary, Color(0xFFFF85B3)],
                    ),
                    barWidth: 6,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                        radius: 6,
                        color: kWhite,
                        strokeWidth: 3,
                        strokeColor: kPrimary,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [kPrimary.withOpacity(0.2), kPrimary.withOpacity(0.0)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getMoodValue(MoodType mood) {
    switch (mood) {
      case MoodType.happy:
        return 5;
      case MoodType.good:
        return 4;
      case MoodType.neutral:
        return 3;
      case MoodType.sad:
        return 2;
      case MoodType.anxious:
        return 1;
      case MoodType.overwhelmed:
        return 0.5;
    }
  }
}
