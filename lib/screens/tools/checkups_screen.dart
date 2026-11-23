import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class CheckupsScreen extends StatelessWidget {
  const CheckupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.checkupsTitle),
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
                  _buildCheckupCard(
                    l10n.checkupFirstVisitTitle,
                    l10n.checkupFirstVisitDesc,
                    Icons.calendar_today_rounded,
                  ),
                  _buildCheckupCard(
                    l10n.checkupMorphologyTitle,
                    l10n.checkupMorphologyDesc,
                    Icons.biotech_rounded,
                  ),
                  _buildCheckupCard(
                    l10n.checkupGlucoseTitle,
                    l10n.checkupGlucoseDesc,
                    Icons.bloodtype_rounded,
                  ),
                  _buildCheckupCard(
                    l10n.checkupFinalVisitsTitle,
                    l10n.checkupFinalVisitsDesc,
                    Icons.health_and_safety_rounded,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          const SafeArea(child: BannerAdWidget()),
        ],
      ),
    );
  }

  Widget _buildCheckupCard(String title, String desc, IconData icon) {
    return GestureDetector(
      onTap: () => AdService().showInterstitialIfReady(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: AppTheme.primaryColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  const SizedBox(height: 4),
                  Text(desc, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
