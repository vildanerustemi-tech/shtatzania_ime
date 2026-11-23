import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/baby_names_controller.dart';
import '../../domain/entities/baby_name.dart';

class FavoriteNamesScreen extends StatefulWidget {
  const FavoriteNamesScreen({super.key});

  @override
  State<FavoriteNamesScreen> createState() => _FavoriteNamesScreenState();
}

class _FavoriteNamesScreenState extends State<FavoriteNamesScreen> {
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 24.0;

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<BabyNamesController>().loadFavorites(userId);
    }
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
            l10n.favoritesTitle,
            style: const TextStyle(
              color: kTextDark,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: -1.0,
            ),
          ),
          centerTitle: false,
        ),
        body: Consumer<BabyNamesController>(
          builder: (context, controller, child) {
            if (controller.favorites.isEmpty) {
              return _buildEmptyState(l10n);
            }

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: controller.favorites.length,
              itemBuilder: (context, index) {
                final name = controller.favorites[index];
                return _buildFavoriteItem(name, l10n);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: kWhite, shape: BoxShape.circle),
              child: const Icon(Icons.bookmark_border_rounded, size: 64, color: Color(0xFFF8DCE8)),
            ),
            const SizedBox(height: 32),
            Text(
              l10n.noSavedNames,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.savedNamesSubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoriteItem(BabyName name, AppLocalizations l10n) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    // Normalize gender for color matching
    final String g = name.gender.toLowerCase();
    final bool isBoy = g.contains('djalë') || g.contains('boy');
    final bool isGirl = g.contains('vajzë') || g.contains('girl');

    final Color genderColor = isBoy
        ? const Color(0xFF42A5F5)
        : (isGirl ? const Color(0xFFFF5F9E) : const Color(0xFF7E57C2));

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showNameDetails(name, l10n),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: genderColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      name.name[0],
                      style: TextStyle(color: genderColor, fontSize: 24, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.name,
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark, letterSpacing: -0.3),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        name.origin,
                        style: TextStyle(color: genderColor, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => context.read<BabyNamesController>().toggleFavorite(name, userId),
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
                    child: Icon(Icons.delete_outline_rounded, color: Colors.red.shade300, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showNameDetails(BabyName name, AppLocalizations l10n) {
    final String g = name.gender.toLowerCase();
    final bool isBoy = g.contains('djalë') || g.contains('boy');
    final bool isGirl = g.contains('vajzë') || g.contains('girl');

    final Color genderColor = isBoy
        ? const Color(0xFF42A5F5)
        : (isGirl ? const Color(0xFFFF5F9E) : const Color(0xFF7E57C2));

    final String displayGender = isBoy ? l10n.boy : (isGirl ? l10n.girl : l10n.unisex);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(28, 16, 28, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  name.name,
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -1.5),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: genderColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    displayGender.toUpperCase(),
                    style: TextStyle(color: genderColor, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildDetailSection(l10n.meaningLabelCaps, name.meaning, genderColor),
            const SizedBox(height: 24),
            _buildDetailSection(l10n.originLabelCaps, name.origin, genderColor),
            const SizedBox(height: 24),
            _buildDetailSection(l10n.popularityLabelCaps, name.popularity, genderColor),
            const SizedBox(height: 24),
            _buildDetailSection(l10n.whyChooseLabelCaps, name.whyChoose, genderColor),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailSection(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 11, letterSpacing: 1.2),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF424242), fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
