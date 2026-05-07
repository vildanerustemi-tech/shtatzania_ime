import 'package:flutter/material.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';

class VitaminsScreen extends StatelessWidget {
  const VitaminsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text('Витамини и суплементи'),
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
                    _buildVitaminCard(
                      'Фолна киселина',
                      'Клучна за развојот на невралната цевка на бебето во првите недели.',
                      '400-800 mcg',
                      Icons.health_and_safety_outlined,
                    ),
                    _buildVitaminCard(
                      'Железо',
                      'Помага во пренесување на кислород до бебето и спречува анемија кај мајката.',
                      '27 mg',
                      Icons.bloodtype_outlined,
                    ),
                    _buildVitaminCard(
                      'Калциум',
                      'Важен за развој на коските и забите на бебето.',
                      '1000 mg',
                      Icons.accessibility_new,
                    ),
                    _buildVitaminCard(
                      'Витамин Д',
                      'Помага на телото да го апсорбира калциумот и го поддржува имунитетот.',
                      '600 IU',
                      Icons.wb_sunny_outlined,
                    ),
                    _buildVitaminCard(
                      'Омега-3 (DHA)',
                      'Важно за развојот на мозокот и очите на бебето.',
                      '200-300 mg',
                      Icons.psychology_outlined,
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

  Widget _buildVitaminCard(String name, String desc, String dosage, IconData icon) {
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8A0BF).withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(dosage, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFE8A0BF))),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(desc, style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
