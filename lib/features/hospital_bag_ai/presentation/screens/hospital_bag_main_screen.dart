import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import '../../domain/entities/hospital_bag_item.dart';
import '../controllers/hospital_bag_controller.dart';
import 'hospital_bag_onboarding_screen.dart';

class HospitalBagMainScreen extends StatefulWidget {
  const HospitalBagMainScreen({super.key});

  @override
  State<HospitalBagMainScreen> createState() => _HospitalBagMainScreenState();
}

class _HospitalBagMainScreenState extends State<HospitalBagMainScreen> {
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<HospitalBagController>().loadChecklist(userId);
    }
  }

  void _shareChecklist(HospitalBagChecklist checklist, AppLocalizations l10n) {
    String text = '${l10n.hospitalBagShareTitle((checklist.progress * 100).toInt())}\n\n';
    for (var cat in checklist.categories) {
      text += '📍 ${cat.title}\n';
      for (var item in cat.items) {
        text += '${item.isCompleted ? "✅" : "⬜"} ${item.name}\n';
      }
      text += '\n';
    }
    text += l10n.shoppingShareFooter;
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          primary: kPrimary,
          surface: kWhite,
          background: kBackground,
        ),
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
            l10n.hospitalBagTitle,
            style: const TextStyle(
              color: kTextDark,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: -1.0,
            ),
          ),
          centerTitle: false,
          actions: [
            Consumer<HospitalBagController>(
              builder: (context, controller, child) {
                if (controller.checklist == null) return const SizedBox.shrink();
                return IconButton(
                  onPressed: () => _shareChecklist(controller.checklist!, l10n),
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: kPrimary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.ios_share_rounded, color: kPrimary, size: 20),
                  ),
                );
              },
            ),
            IconButton(
              onPressed: () => _showResetConfirmation(l10n),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.refresh_rounded, color: kTextDark, size: 20),
              ),
              tooltip: l10n.hospitalBagResetTooltip,
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Consumer<HospitalBagController>(
          builder: (context, controller, child) {
            final checklist = controller.checklist;

            if (controller.isLoading) {
              return _buildLoadingState(l10n);
            }

            if (checklist == null) {
              return _buildEmptyState(l10n);
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeaderInfo(checklist, l10n),
                      const SizedBox(height: 24),
                      _buildProgressCard(checklist, l10n),
                      const SizedBox(height: 32),
                      _buildAIRecommendationCard(l10n),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ),
                ...checklist.categories.map((cat) => SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: _buildCategorySection(cat, l10n),
                )),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  void _showResetConfirmation(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(l10n.hospitalBagResetTitle, style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text(l10n.hospitalBagResetDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.anulo.toUpperCase(), style: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HospitalBagOnboardingScreen()),
              );
            },
            child: Text(l10n.hospitalBagRestartBtn, style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInfo(HospitalBagChecklist checklist, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildInfoChip(_getLocalizedDeliveryType(checklist.deliveryType, l10n), Icons.child_friendly_rounded, const Color(0xFF42A5F5)),
              const SizedBox(width: 10),
              _buildInfoChip(_getLocalizedSeason(checklist.season, l10n), Icons.wb_sunny_rounded, const Color(0xFFFFA726)),
            ],
          ),
        ),
      ],
    );
  }

  String _getLocalizedDeliveryType(String type, AppLocalizations l10n) {
    final t = type.toLowerCase();
    if (t.contains('natyrale') || t.contains('natural')) return l10n.deliveryNatural;
    if (t.contains('c-section') || t.contains('operacion')) return l10n.deliveryCSection;
    return l10n.deliveryNotDecided;
  }

  String _getLocalizedSeason(String season, AppLocalizations l10n) {
    final s = season.toLowerCase();
    if (s.contains('pranver') || s.contains('spring')) return l10n.seasonSpring;
    if (s.contains('verë') || s.contains('summer')) return l10n.seasonSummer;
    if (s.contains('vjesht') || s.contains('autumn')) return l10n.seasonAutumn;
    if (s.contains('dimër') || s.contains('winter')) return l10n.seasonWinter;
    return season;
  }

  Widget _buildInfoChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(HospitalBagChecklist checklist, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.06), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: CircularProgressIndicator(
                  value: checklist.progress,
                  strokeWidth: 10,
                  backgroundColor: kPrimary.withOpacity(0.1),
                  color: kPrimary,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(checklist.progress * 100).toInt()}%',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: kTextDark),
                  ),
                  Text(
                    l10n.hospitalBagReady,
                    style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: 28),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hospitalBagReadiness,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                ),
                const SizedBox(height: 6),
                Text(
                  checklist.progress >= 1.0
                    ? l10n.hospitalBagSuccess
                    : l10n.hospitalBagPending,
                  style: const TextStyle(fontSize: 13, color: kTextGrey, fontWeight: FontWeight.w500, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIRecommendationCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFFE1BEE7).withOpacity(0.3), const Color(0xFFF3E5F5).withOpacity(0.2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(kCardRadius),
        border: Border.all(color: const Color(0xFFE1BEE7).withOpacity(0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded, color: Color(0xFF7E57C2), size: 32),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hospitalBagAiTip,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Color(0xFF7E57C2), letterSpacing: 1.2),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.hospitalBagAiTipDesc,
                  style: const TextStyle(fontSize: 14, height: 1.4, color: Color(0xFF4527A0), fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(HospitalBagCategory category, AppLocalizations l10n) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 16, left: 4),
            child: Row(
              children: [
                _getCategoryIcon(category.title),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    category.title.toUpperCase(),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildChecklistItem(category.title, category.items[index], l10n),
            childCount: category.items.length,
          ),
        ),
      ],
    );
  }

  Widget _getCategoryIcon(String title) {
    IconData icon;
    Color color;
    final lowerTitle = title.toLowerCase();

    if (lowerTitle.contains('bebi') || lowerTitle.contains('baby')) {
      icon = Icons.child_care_rounded;
      color = const Color(0xFF42A5F5);
    } else if (lowerTitle.contains('nëna') || lowerTitle.contains('mother') || lowerTitle.contains('mami')) {
      icon = Icons.pregnant_woman_rounded;
      color = kPrimary;
    } else if (lowerTitle.contains('dokument') || lowerTitle.contains('document')) {
      icon = Icons.description_rounded;
      color = const Color(0xFF7E57C2);
    } else if (lowerTitle.contains('higjien') || lowerTitle.contains('hygiene')) {
      icon = Icons.clean_hands_rounded;
      color = const Color(0xFF26C6DA);
    } else {
      icon = Icons.shopping_bag_rounded;
      color = kTextGrey;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
      child: Icon(icon, size: 16, color: color),
    );
  }

  Widget _buildChecklistItem(String categoryTitle, HospitalBagItem item, AppLocalizations l10n) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(item.isCompleted ? 0.01 : 0.03),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: item.isCompleted ? kPrimary.withOpacity(0.05) : Colors.transparent,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.read<HospitalBagController>().toggleItem(categoryTitle, item.name),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 20, 16),
            child: Row(
              children: [
                Checkbox(
                  value: item.isCompleted,
                  activeColor: kPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  onChanged: (val) => context.read<HospitalBagController>().toggleItem(categoryTitle, item.name),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                          color: item.isCompleted ? kTextGrey.withOpacity(0.6) : kTextDark,
                        ),
                      ),
                      if (item.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            item.description,
                            style: TextStyle(
                              fontSize: 13,
                              color: item.isCompleted ? kTextGrey.withOpacity(0.4) : kTextGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (item.priority == 'high' && !item.isCompleted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l10n.hospitalBagEssential,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
          const SizedBox(height: 32),
          Text(
            l10n.hospitalBagPreparing,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.hospitalBagPersonalizing,
            style: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: kWhite, shape: BoxShape.circle, boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.05), blurRadius: 20)]),
              child: const Icon(Icons.shopping_bag_rounded, size: 64, color: Color(0xFFF8DCE8)),
            ),
            const SizedBox(height: 32),
            Text(
              l10n.hospitalBagEmptyTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.hospitalBagEmptyDesc,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const HospitalBagOnboardingScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimary,
                  foregroundColor: kWhite,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 5,
                  shadowColor: kPrimary.withOpacity(0.3),
                ),
                child: Text(l10n.hospitalBagCreateBtn, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
