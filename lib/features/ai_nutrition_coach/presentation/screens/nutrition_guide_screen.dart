import 'package:flutter/material.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';

class NutritionGuideScreen extends StatelessWidget {
  const NutritionGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Udhëzuesi i Ushqimit')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildTrimesterCard(
            'Tremujori i Parë',
            'Fokusi: Acid Folic dhe mbështetje për mundimet e mëngjesit.',
            ['Spinaq', 'Vezë', 'Xhenxhefil', 'Agrume'],
            Icons.looks_one_rounded,
            Colors.pink.shade300,
          ),
          const SizedBox(height: 16),
          _buildTrimesterCard(
            'Tremujori i Dytë',
            'Fokusi: Kalcium dhe Hekur për rritjen e shpejtë të bebit.',
            ['Qumësht/Jogurt', 'Mish pa yndyrë', 'Arra', 'Thjerrëza'],
            Icons.looks_two_rounded,
            Colors.blue.shade300,
          ),
          const SizedBox(height: 16),
          _buildTrimesterCard(
            'Tremujori i Tretë',
            'Fokusi: Energji dhe përgatitje për lindjen.',
            ['Drithëra integrale', 'Peshk (Omega-3)', 'Fruta të thara', 'Avokado'],
            Icons.looks_3_rounded,
            Colors.orange.shade300,
          ),
          const SizedBox(height: 16),
          _buildTrimesterCard(
            'Pas Lindjes & Gjidhënia',
            'Fokusi: Rikuperim dhe cilësia e qumështit.',
            ['Tërshërë', 'Oriz', 'Fruta të freskëta', 'Shumë lëngje'],
            Icons.child_friendly_rounded,
            Colors.green.shade300,
          ),
          const SizedBox(height: 32),
          _buildSafetyTip(),
        ],
      ),
    );
  }

  Widget _buildTrimesterCard(String title, String desc, List<String> foods, IconData icon, Color color) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Text(desc, style: const TextStyle(fontSize: 14, height: 1.4)),
          const SizedBox(height: 16),
          const Text('Ushqime kyçe:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: foods.map((f) => Chip(
              label: Text(f, style: const TextStyle(fontSize: 11)),
              backgroundColor: color.withOpacity(0.1),
              side: BorderSide.none,
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyTip() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Kujdes: Shmangni mishin e papjekur, qumështin e papasterizuar dhe peshkun me nivel të lartë zhive.',
              style: TextStyle(fontSize: 13, color: Colors.redAccent, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
