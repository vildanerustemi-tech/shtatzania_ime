import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.food),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(l10n.nutritionRecommendedFoods, Colors.green),
                  const SizedBox(height: 16),
                  _buildNutritionCard(
                    l10n.nutritionFruitsVegTitle,
                    l10n.nutritionFruitsVegDesc,
                    Icons.restaurant_rounded,
                    Colors.green,
                  ),
                  _buildNutritionCard(
                    l10n.nutritionWholeGrainsTitle,
                    l10n.nutritionWholeGrainsDesc,
                    Icons.bakery_dining_rounded,
                    Colors.brown,
                  ),
                  _buildNutritionCard(
                    l10n.nutritionProteinsTitle,
                    l10n.nutritionProteinsDesc,
                    Icons.kebab_dining_rounded,
                    Colors.orange,
                  ),
                  const SizedBox(height: 32),
                  _buildSectionTitle(l10n.nutritionFoodsToAvoid, Colors.red),
                  const SizedBox(height: 16),
                  _buildNutritionCard(
                    l10n.nutritionRawMeatTitle,
                    l10n.nutritionRawMeatDesc,
                    Icons.warning_amber_rounded,
                    Colors.red,
                  ),
                  _buildNutritionCard(
                    l10n.nutritionHighMercuryFishTitle,
                    l10n.nutritionHighMercuryFishDesc,
                    Icons.no_meals_rounded,
                    Colors.red,
                  ),
                  _buildNutritionCard(
                    l10n.nutritionUnpasteurizedCheeseTitle,
                    l10n.nutritionUnpasteurizedCheeseDesc,
                    Icons.block_flipped,
                    Colors.red,
                  ),
                ],
              ),
            ),
          ),
          const SafeArea(child: BannerAdWidget()),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildNutritionCard(String title, String desc, IconData icon, Color color) {
    return GestureDetector(
      onTap: () => AdService().showInterstitialIfReady(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
