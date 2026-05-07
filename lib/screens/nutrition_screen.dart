import 'package:flutter/material.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text('Исхрана во бременост'),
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
                    _buildSectionHeader('Храна за јадење ✅', Colors.green),
                    const SizedBox(height: 12),
                    _buildFoodCard('Овошје и зеленчук', 'Богати со витамини, влакна и минерали. Се препорачуваат најмалку 5 порции дневно.', Icons.apple),
                    _buildFoodCard('Протеини', 'Посно месо, пилешко, јајца и грав се клучни за развојот на бебето.', Icons.egg_alt),
                    _buildFoodCard('Млечни производи', 'Одличен извор на калциум за коските на бебето.', Icons.local_drink),
                    
                    const SizedBox(height: 32),
                    _buildSectionHeader('Храна за избегнување ❌', Colors.redAccent),
                    const SizedBox(height: 12),
                    _buildFoodCard('Сурово месо/риба', 'Може да содржи бактерии како листерија или салмонела.', Icons.no_food),
                    _buildFoodCard('Непастеризирано млеко', 'Избегнувајте меки сирења како бри или фета ако не се пастеризирани.', Icons.warning_amber_rounded),
                    _buildFoodCard('Алкохол', 'Не постои безбедна количина на алкохол за време на бременоста.', Icons.no_drinks),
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

  Widget _buildSectionHeader(String title, Color color) {
    return Text(
      title,
      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
    );
  }

  Widget _buildFoodCard(String title, String description, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            child: Icon(icon, color: const Color(0xFFE8A0BF)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                const SizedBox(height: 6),
                Text(description, style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
