import 'package:flutter/material.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';

class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text('Безбедни вежби'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF4E342E),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Активноста во бременост е важна за вашето здравје и здравјето на бебето.',
                      style: TextStyle(fontSize: 16, color: Color(0xFF8D6E63)),
                    ),
                    const SizedBox(height: 24),
                    _buildExerciseCard(
                      'Пешачење',
                      'Најдобриот начин да останете во форма без прекумерен напор. Пешачете барем 30 минути дневно.',
                      Icons.directions_walk_rounded,
                    ),
                    _buildExerciseCard(
                      'Пренатална јога',
                      'Помага за релаксација, флексибилност и правилно дишење, што е клучно за породувањето.',
                      Icons.self_improvement_rounded,
                    ),
                    _buildExerciseCard(
                      'Пливање',
                      'Водата ја намалува тежината и притисокот врз зглобовите и грбот.',
                      Icons.pool_rounded,
                    ),
                    _buildExerciseCard(
                      'Кегелови вежби',
                      'Ги зајакнуваат мускулите на карличното дно, што помага во контрола на мочниот меур.',
                      Icons.fitness_center_rounded,
                    ),
                    _buildExerciseCard(
                      'Лесно истегнување',
                      'Ја намалува болката во грбот и ја подобрува циркулацијата.',
                      Icons.accessibility_new_rounded,
                    ),
                  ],
                ),
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseCard(String title, String desc, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8A0BF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: const Color(0xFFE8A0BF), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                const SizedBox(height: 8),
                Text(desc, style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
