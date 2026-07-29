import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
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

  void _shareChecklist(HospitalBagChecklist checklist) {
    String text = 'Lista ime e çantës së spitalit (Përgatitja: ${(checklist.progress * 100).toInt()}%)\n\n';
    for (var cat in checklist.categories) {
      text += '📍 ${cat.title}\n';
      for (var item in cat.items) {
        text += '${item.isCompleted ? "✅" : "⬜"} ${item.name}\n';
      }
      text += '\n';
    }
    text += 'Gjetur me ndihmën e AI në aplikacionin "Shtatzania Ime".';
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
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
          title: const Text(
            'Çanta e Spitalit',
            style: TextStyle(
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
                  onPressed: () => _shareChecklist(controller.checklist!),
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
              onPressed: () => _showResetConfirmation(),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.refresh_rounded, color: kTextDark, size: 20),
              ),
              tooltip: 'Rifillo listën',
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Consumer<HospitalBagController>(
          builder: (context, controller, child) {
            final checklist = controller.checklist;

            if (controller.isLoading) {
              return _buildLoadingState();
            }

            if (checklist == null) {
              return _buildEmptyState();
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeaderInfo(checklist),
                      const SizedBox(height: 24),
                      _buildProgressCard(checklist),
                      const SizedBox(height: 32),
                      _buildAIRecommendationCard(),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ),
                ...checklist.categories.map((cat) => SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: _buildCategorySection(cat),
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

  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Rifillo Listën?', style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text('Kjo do të fshijë progresin aktual dhe do t\'ju lejojë të gjeneroni një listë të re me AI.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ANULO', style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HospitalBagOnboardingScreen()),
              );
            },
            child: const Text('RIFILLONI', style: TextStyle(color: kPrimary, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInfo(HospitalBagChecklist checklist) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildInfoChip(checklist.deliveryType, Icons.child_friendly_rounded, const Color(0xFF42A5F5)),
            const SizedBox(width: 10),
            _buildInfoChip(checklist.season, Icons.wb_sunny_rounded, const Color(0xFFFFA726)),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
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

  Widget _buildProgressCard(HospitalBagChecklist checklist) {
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
                  const Text(
                    'GATI',
                    style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1),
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
                const Text(
                  'Gatishmëria',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                ),
                const SizedBox(height: 6),
                Text(
                  checklist.progress >= 1.0 
                    ? 'Ju jeni 100% e përgatitur për spitalin! 🎉'
                    : 'Keni ende edhe pak produkte për të përfunduar.',
                  style: TextStyle(fontSize: 13, color: kTextGrey, fontWeight: FontWeight.w500, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIRecommendationCard() {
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
      child: const Row(
        children: [
          Icon(Icons.auto_awesome_rounded, color: Color(0xFF7E57C2), size: 32),
          SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KËSHILLË AI',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Color(0xFF7E57C2), letterSpacing: 1.2),
                ),
                SizedBox(height: 4),
                Text(
                  'Mbani çantën në një vend lehtësisht të arritshëm dhe njoftoni partnerin tuaj.',
                  style: TextStyle(fontSize: 14, height: 1.4, color: Color(0xFF4527A0), fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(HospitalBagCategory category) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 16, left: 4),
            child: Row(
              children: [
                _getCategoryIcon(category.title),
                const SizedBox(width: 12),
                Text(
                  category.title.toUpperCase(),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
                ),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildChecklistItem(category.title, category.items[index]),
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
    
    if (lowerTitle.contains('bebi')) {
      icon = Icons.child_care_rounded;
      color = const Color(0xFF42A5F5);
    } else if (lowerTitle.contains('nëna')) {
      icon = Icons.pregnant_woman_rounded;
      color = kPrimary;
    } else if (lowerTitle.contains('dokument')) {
      icon = Icons.description_rounded;
      color = const Color(0xFF7E57C2);
    } else if (lowerTitle.contains('higjien')) {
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

  Widget _buildChecklistItem(String categoryTitle, HospitalBagItem item) {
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
                    child: const Text(
                      'KYÇE',
                      style: TextStyle(color: Colors.redAccent, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
          const SizedBox(height: 32),
          const Text(
            'AI po përgatit listën...',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Personalizimi sipas stinës dhe lindjes',
            style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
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
            const Text(
              'Çanta e spitalit është bosh',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            Text(
              'Lejoni AI të gjenerojë një listë të personalizuar të gjithçkaje që ju nevojitet për veten dhe bebin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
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
                child: const Text('KRIJO LISTËN ME AI', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
