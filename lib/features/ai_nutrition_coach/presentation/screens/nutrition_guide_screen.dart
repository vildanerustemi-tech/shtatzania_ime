import 'package:flutter/material.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';

class NutritionGuideScreen extends StatelessWidget {
  const NutritionGuideScreen({super.key});

  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kCardRadius = 28.0;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Udhëzuesi Nutricional',
            style: TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -1.0),
          ),
          centerTitle: false,
        ),
        body: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
          children: [
            _buildIntroCard(),
            const SizedBox(height: 32),
            _buildSectionTitle('Ushqimi sipas Fazave'),
            const SizedBox(height: 20),
            _buildTrimesterCard(
              'Tremujori i Parë',
              'Fokusi: Acid Folic dhe mbështetje për mundimet e mëngjesit.',
              ['Spinaq', 'Vezë', 'Xhenxhefil', 'Agrume'],
              Icons.looks_one_rounded,
              const Color(0xFFF06292),
            ),
            const SizedBox(height: 20),
            _buildTrimesterCard(
              'Tremujori i Dytë',
              'Fokusi: Kalcium dhe Hekur për rritjen e shpejtë të bebit.',
              ['Jogurt', 'Mish pa yndyrë', 'Arra', 'Thjerrëza'],
              Icons.looks_two_rounded,
              const Color(0xFF4FC3F7),
            ),
            const SizedBox(height: 20),
            _buildTrimesterCard(
              'Tremujori i Tretë',
              'Fokusi: Energji dhe përgatitje për lindjen.',
              ['Drithëra', 'Peshk (Omega-3)', 'Fruta të thara', 'Avokado'],
              Icons.looks_3_rounded,
              const Color(0xFFFFB74D),
            ),
            const SizedBox(height: 20),
            _buildTrimesterCard(
              'Pas Lindjes & Gjidhënia',
              'Fokusi: Rikuperim dhe cilësia e qumështit.',
              ['Tërshërë', 'Oriz', 'Fruta të freskëta', 'Shumë lëngje'],
              Icons.child_friendly_rounded,
              const Color(0xFF81C784),
            ),
            const SizedBox(height: 40),
            _buildSafetySection(),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ushqimi është ilaç',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mësoni si të ushqeni trupin tuaj dhe bebin në çdo hap të këtij rrugëtimi të mrekullueshëm.',
                  style: TextStyle(color: kTextGrey, fontSize: 14, height: 1.5, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Icon(Icons.auto_awesome_rounded, color: kPrimary, size: 40),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
    );
  }

  Widget _buildTrimesterCard(String title, String desc, List<String> foods, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF424242), fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 24),
                Text(
                  'USHQIMET E REKOMANDUARA',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2, color: color),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: foods.map((f) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: color.withOpacity(0.1), width: 1),
                    ),
                    child: Text(
                      f,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color.withOpacity(0.8)),
                    ),
                  )).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetySection() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.shade400, Colors.red.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.red.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: kWhite, size: 24),
              SizedBox(width: 12),
              Text(
                'KUJDES & SIGURI',
                style: TextStyle(fontWeight: FontWeight.w900, color: kWhite, fontSize: 14, letterSpacing: 1.5),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Gjatë shtatzënisë është jetike të shmangni mishin e papjekur (sushi, steak tartar), qumështin e papasterizuar dhe peshqit me nivel të lartë zhive.',
            style: TextStyle(fontSize: 14, color: kWhite, fontWeight: FontWeight.w600, height: 1.6),
          ),
        ],
      ),
    );
  }
}
