import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/pregnancy_scan.dart';

class ScanResultScreen extends StatelessWidget {
  final PregnancyScan scan;

  const ScanResultScreen({super.key, required this.scan});

  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kSuccess = Color(0xFF4CAF50);
  static const kWarning = Color(0xFFF9A825);
  static const kInfo = Color(0xFF42A5F5);
  static const kCardRadius = 28.0;

  void _shareAnalysis(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final analysis = scan.analysis;
    final text = l10n.aiScanShareText(analysis.summary);
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final analysis = scan.analysis;
    final l10n = AppLocalizations.of(context)!;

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
          title: Text(
            l10n.aiScanResultTitle,
            style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -1.0),
          ),
          actions: [
            IconButton(
              onPressed: () => _shareAnalysis(context),
              icon: const Icon(Icons.ios_share_rounded, color: kTextDark),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMainSummaryCard(l10n, analysis.summary),
              const SizedBox(height: 32),
              if (analysis.explainedValues.isNotEmpty) ...[
                _buildSectionLabel(l10n.aiScanDetailsSection),
                const SizedBox(height: 16),
                ...analysis.explainedValues.map((v) => _buildValueCard(v)),
                const SizedBox(height: 32),
              ],
              _buildInfoSection(l10n.aiScanImportantPoints, analysis.importantPoints, kInfo, Icons.insights_rounded),
              const SizedBox(height: 24),
              _buildInfoSection(l10n.aiScanAttentionPoints, analysis.attentionPoints, kWarning, Icons.warning_amber_rounded),
              const SizedBox(height: 24),
              _buildInfoSection(l10n.aiScanDoctorQuestions, analysis.doctorQuestions, kSuccess, Icons.contact_support_rounded),
              const SizedBox(height: 40),
              _buildProfessionalDisclaimer(l10n),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildMainSummaryCard(AppLocalizations l10n, String summary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kPrimary, Color(0xFFFF85B3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(kCardRadius + 4),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: kWhite.withOpacity(0.2), shape: BoxShape.circle),
                child: const Icon(Icons.auto_awesome_rounded, color: kWhite, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.aiScanMainSummary,
                style: const TextStyle(color: kWhite, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.2),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            summary,
            style: const TextStyle(color: kWhite, fontSize: 16, height: 1.6, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildValueCard(ExplainedValue v) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    v.name,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: kTextDark),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: kPrimary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    v.value,
                    style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              v.explanation,
              style: TextStyle(fontSize: 14, color: kTextDark.withOpacity(0.7), height: 1.5, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, List<String> items, Color color, IconData icon) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(Icons.check_rounded, size: 10, color: color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF424242), height: 1.5),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildProfessionalDisclaimer(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.medical_services_outlined, color: Color(0xFF1976D2), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aiScanProfessionalAdvice,
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1976D2), fontSize: 11, letterSpacing: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.aiScanProfessionalAdviceText,
                  style: TextStyle(fontSize: 13, height: 1.5, color: Colors.blue.shade900, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
