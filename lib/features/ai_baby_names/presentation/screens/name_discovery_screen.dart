import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/baby_names_controller.dart';
import '../../domain/entities/baby_name.dart';
import 'name_comparison_screen.dart';

class NameDiscoveryScreen extends StatefulWidget {
  const NameDiscoveryScreen({super.key});

  @override
  State<NameDiscoveryScreen> createState() => _NameDiscoveryScreenState();
}

class _NameDiscoveryScreenState extends State<NameDiscoveryScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.88);
  int _currentIndex = 0;

  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 32.0;

  void _shareName(BabyName name, AppLocalizations l10n) {
    final text = l10n.shareNameText(name.name, name.meaning, name.origin);
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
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
            l10n.nameDiscoveryTitle,
            style: const TextStyle(
              color: kTextDark,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: -1.0,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NameComparisonScreen()),
                  );
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kPrimary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.compare_arrows_rounded, color: kPrimary, size: 24),
                ),
                tooltip: l10n.compareNamesTooltip,
              ),
            ),
          ],
        ),
        body: Consumer<BabyNamesController>(
          builder: (context, controller, child) {
            final names = controller.generatedNames;
            final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

            if (names.isEmpty) {
              return _buildEmptyState(l10n);
            }

            return Column(
              children: [
                const SizedBox(height: 20),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: names.length,
                    onPageChanged: (index) => setState(() => _currentIndex = index),
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      final name = names[index];
                      return AnimatedScale(
                        scale: _currentIndex == index ? 1.0 : 0.9,
                        duration: const Duration(milliseconds: 300),
                        child: _NameCard(
                          name: name,
                          isFavorite: controller.isFavorite(name.name),
                          onFavoriteToggle: () => controller.toggleFavorite(name, userId),
                          onShare: () => _shareName(name, l10n),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
                _buildPageIndicator(names.length),
                const SizedBox(height: 40),
                _buildInstructions(l10n),
                const SizedBox(height: 40),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPageIndicator(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 6,
          width: _currentIndex == index ? 24 : 6,
          decoration: BoxDecoration(
            color: _currentIndex == index ? kPrimary : kPrimary.withOpacity(0.2),
            borderRadius: BorderRadius.circular(100),
          ),
        );
      }),
    );
  }

  Widget _buildInstructions(AppLocalizations l10n) {
    return Column(
      children: [
        Icon(Icons.swipe_rounded, color: kPrimary.withOpacity(0.4), size: 32),
        const SizedBox(height: 12),
        Text(
          l10n.swipeForMore,
          style: const TextStyle(color: kTextGrey, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.2),
        ),
      ],
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: kWhite, shape: BoxShape.circle),
            child: const Icon(Icons.search_off_rounded, size: 64, color: Color(0xFFF8DCE8)),
          ),
          const SizedBox(height: 32),
          Text(
            l10n.noNamesFound,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.tryChangingFilters,
            style: const TextStyle(color: kTextGrey, fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _NameCard extends StatelessWidget {
  final BabyName name;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onShare;

  const _NameCard({
    required this.name,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEn = l10n.localeName == 'en';

    // Normalize gender for color matching
    final String g = name.gender.toLowerCase();
    final bool isBoy = g.contains('djalë') || g.contains('boy');
    final bool isGirl = g.contains('vajzë') || g.contains('girl');

    final Color genderColor = isBoy
        ? const Color(0xFF42A5F5)
        : (isGirl ? const Color(0xFFFF5F9E) : const Color(0xFF7E57C2));

    final String displayGender = isBoy ? l10n.boy : (isGirl ? l10n.girl : l10n.unisex);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: genderColor.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildGenderBadge(displayGender, genderColor),
                        IconButton(
                          onPressed: onShare,
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: genderColor.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.ios_share_rounded, color: genderColor, size: 20),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Hero(
                      tag: 'name_${name.name}',
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          name.name,
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2D3142),
                            letterSpacing: -2.0,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      name.origin.toUpperCase(),
                      style: TextStyle(
                        fontSize: 13,
                        color: genderColor,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 48),
                    const Divider(height: 1),
                    const SizedBox(height: 32),
                    _buildInfoSection(Icons.auto_awesome_rounded, l10n.meaningLabelCaps, name.meaning, genderColor),
                    const SizedBox(height: 28),
                    _buildInfoSection(Icons.stars_rounded, l10n.whyChooseLabelCaps, name.whyChoose, genderColor),
                    const SizedBox(height: 48),
                    _buildFavoriteButton(genderColor),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildInfoSection(IconData icon, String title, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color.withOpacity(0.6)),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: color.withOpacity(0.7),
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.6,
            color: Color(0xFF424242),
          ),
        ),
      ],
    );
  }

  Widget _buildFavoriteButton(Color color) {
    return GestureDetector(
      onTap: onFavoriteToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isFavorite ? color : Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(isFavorite ? 0.4 : 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(color: color.withOpacity(0.2), width: 1.5),
        ),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFavorite ? Colors.white : color,
          size: 32,
        ),
      ),
    );
  }
}
