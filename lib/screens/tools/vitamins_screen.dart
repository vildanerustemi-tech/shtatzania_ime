import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';

class VitaminsScreen extends StatelessWidget {
  const VitaminsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.vitamins),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24.0),
              children: [
                _buildVitaminCard(
                  context,
                  l10n,
                  l10n.vitaminsFolicAcidTitle,
                  l10n.vitaminsFolicAcidDesc,
                  '400 mcg ${l10n.vitaminsPerDay}',
                  Icons.spa,
                  Colors.green,
                ),
                _buildVitaminCard(
                  context,
                  l10n,
                  l10n.vitaminsIronTitle,
                  l10n.vitaminsIronDesc,
                  '27 mg ${l10n.vitaminsPerDay}',
                  Icons.bloodtype,
                  Colors.red,
                ),
                _buildVitaminCard(
                  context,
                  l10n,
                  l10n.vitaminsCalciumTitle,
                  l10n.vitaminsCalciumDesc,
                  '1000 mg ${l10n.vitaminsPerDay}',
                  Icons.wb_sunny,
                  Colors.orange,
                ),
                _buildVitaminCard(
                  context,
                  l10n,
                  l10n.vitaminsVitaminDTitle,
                  l10n.vitaminsVitaminDDesc,
                  '600 IU ${l10n.vitaminsPerDay}',
                  Icons.light_mode,
                  Colors.blue,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppTheme.primaryColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.vitaminsConsultDoctor,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SafeArea(child: BannerAdWidget()),
        ],
      ),
    );
  }

  Widget _buildVitaminCard(
    BuildContext context,
    AppLocalizations l10n,
    String name,
    String desc,
    String dose,
    IconData icon,
    Color color,
  ) {
    return GestureDetector(
      onTap: () => AdService().showInterstitialIfReady(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 8),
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
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.vitaminsDoseLabel} $dose',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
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
