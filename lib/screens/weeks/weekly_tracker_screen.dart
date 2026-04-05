import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/screens/weeks/week_detail_screen.dart';
import 'package:shtatzania_ime_new/models/week_data.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/utils/week_image_mapper.dart';
import '../../data/pregnancy_data.dart';

class WeeklyTrackerScreen extends StatelessWidget {
  const WeeklyTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Udhëtimi Javor'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: PregnancyData.weeks.length + (PregnancyData.weeks.length ~/ 5),
        itemBuilder: (context, index) {
          if (index != 0 && index % 6 == 5) {
            return const BannerAdWidget();
          }
          
          final actualIndex = index - (index ~/ 6);
          if (actualIndex >= PregnancyData.weeks.length) return null;
          
          final weekData = PregnancyData.weeks[actualIndex];
          final week = weekData.week;
          final trimester = week <= 12 ? 1 : (week <= 26 ? 2 : 3);
          
          return _buildWeekCard(context, weekData, trimester);
        },
      ),
    );
  }

  Widget _buildWeekCard(BuildContext context, WeekData weekData, int trimester) {
    final week = weekData.week;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WeekDetailScreen(weekData: weekData),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    WeekImageMapper.getFetusImage(week),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Text(
                        '$week',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Java $week',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Trimetri $trimester',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
