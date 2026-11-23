import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../utils/shopping_category_helper.dart';
import '../../domain/entities/baby_product.dart';
import '../controllers/shopping_controller.dart';
import 'product_analysis_result_screen.dart';

class ScanHistoryScreen extends StatefulWidget {
  final bool onlyFavorites;
  const ScanHistoryScreen({super.key, this.onlyFavorites = false});

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kCardRadius = 28.0;

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<ShoppingController>().loadData(userId);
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
            widget.onlyFavorites ? l10n.shoppingFavoritesTitle : l10n.shoppingHistoryTitle,
            style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -1.0),
          ),
          centerTitle: false,
        ),
        body: Consumer<ShoppingController>(
          builder: (context, controller, child) {
            final history = widget.onlyFavorites
                ? controller.scanHistory.where((s) => s.isFavorite).toList()
                : controller.scanHistory;

            if (history.isEmpty) {
              return _buildEmptyState(l10n);
            }

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final scan = history[index];
                return _buildHistoryItem(scan, l10n);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    final bool isFav = widget.onlyFavorites;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: kWhite, shape: BoxShape.circle),
              child: Icon(
                isFav ? Icons.star_outline_rounded : Icons.history_rounded,
                size: 64,
                color: const Color(0xFFF8DCE8)
              ),
            ),
            const SizedBox(height: 32),
            Text(
              isFav ? l10n.shoppingNoFavoritesTitle : l10n.shoppingNoHistoryTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            Text(
              isFav
                ? l10n.shoppingNoFavoritesSubtitle
                : l10n.shoppingNoHistorySubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(BabyProductScan scan, AppLocalizations l10n) {
    final analysis = scan.analysis;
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
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductAnalysisResultScreen(scan: scan),
              ),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Hero(
                  tag: 'product_img_${scan.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: scan.imageUrl != null
                        ? Image.network(scan.imageUrl!, width: 70, height: 70, fit: BoxFit.cover)
                        : Container(
                            width: 70, height: 70,
                            decoration: BoxDecoration(color: kBackground, borderRadius: BorderRadius.circular(16)),
                            child: const Icon(Icons.shopping_bag_outlined, color: kPrimary),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              analysis.productName,
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: kTextDark, letterSpacing: -0.3),
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (scan.isFavorite)
                            const Icon(Icons.star_rounded, color: Color(0xFFFFD54F), size: 18),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ShoppingCategoryHelper.localizeCategory(analysis.category, l10n),
                        style: const TextStyle(color: kPrimary, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd MMMM, yyyy', l10n.localeName).format(scan.createdAt),
                        style: const TextStyle(color: kTextGrey, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
