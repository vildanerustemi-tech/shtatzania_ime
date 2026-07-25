import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/models/who_guideline.dart';

class WhoGuidelineDetailScreen extends StatelessWidget {
  final WhoGuideline guideline;

  const WhoGuidelineDetailScreen({super.key, required this.guideline});

  @override
  Widget build(BuildContext context) {
    Color catColor;
    switch (guideline.category) {
      case 'Ushqyerja': catColor = const Color(0xFF6BCB77); break;
      case 'Aktiviteti Fizik': catColor = const Color(0xFF4D96FF); break;
      case 'Kujdesi Klinik': catColor = const Color(0xFFFF6B6B); break;
      case 'Shëndeti Mendor': catColor = const Color(0xFF9B72AA); break;
      default: catColor = AppTheme.primaryColor;
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(context, catColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(catColor),
                  const SizedBox(height: 24),
                  _buildImportanceBadge(),
                  const SizedBox(height: 24),
                  _buildContentSection(),
                  if (guideline.recommendationsSq.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    _buildRecommendationsSection(catColor),
                  ],
                  const SizedBox(height: 32),
                  _buildTagsSection(),
                  const SizedBox(height: 40),
                  _buildFooter(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, Color catColor) {
    return SliverAppBar(
      expandedHeight: 0,
      pinned: true,
      elevation: 0,
      backgroundColor: AppTheme.backgroundColor,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        guideline.category,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: catColor,
          letterSpacing: 1.2,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      centerTitle: true,
    );
  }

  Widget _buildHeader(Color catColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          guideline.titleSq,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: AppTheme.textPrimary,
            height: 1.2,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.timer_outlined, size: 14, color: AppTheme.primaryColor),
                  const SizedBox(width: 6),
                  Text(
                    "${guideline.estimatedReadTime} min lexim",
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              "Përditësuar: ${DateFormat('dd MMM yyyy').format(guideline.lastUpdated)}",
              style: TextStyle(color: AppTheme.textTertiary, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImportanceBadge() {
    Color color;
    String label;
    IconData icon;

    switch (guideline.importance) {
      case GuidelineImportance.critical:
        color = const Color(0xFFFF4B4B);
        label = "REKOMANDIM KRITIK";
        icon = Icons.warning_amber_rounded;
        break;
      case GuidelineImportance.high:
        color = const Color(0xFFFF9F29);
        label = "RËNDËSI E LARTË";
        icon = Icons.priority_high_rounded;
        break;
      default:
        color = AppTheme.primaryColor;
        label = "UDHËZIM I PËRGJITHSHËM";
        icon = Icons.info_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Përmbledhja",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          guideline.contentSq,
          style: TextStyle(
            fontSize: 16,
            color: AppTheme.textPrimary.withOpacity(0.8),
            height: 1.6,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationsSection(Color themeColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Rekomandimet Specifike",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...guideline.recommendationsSq.map((rec) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Icon(Icons.check_circle_rounded, size: 18, color: themeColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  rec,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        )).toList(),
      ],
    );
  }

  Widget _buildTagsSection() {
    if (guideline.tags.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Tags",
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppTheme.textTertiary,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: guideline.tags.map((tag) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.textTertiary.withOpacity(0.2)),
            ),
            child: Text(
              "#$tag",
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.gavel_rounded, size: 18, color: AppTheme.textTertiary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Mohimi i Përgjegjësisë",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            guideline.disclaimerSq,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
          if (guideline.referenceUrl != null) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              "Burimi: World Health Organization (WHO)",
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.textTertiary,
                fontStyle: FontStyle.italic,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
