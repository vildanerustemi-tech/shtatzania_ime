import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/baby_product.dart';
import '../controllers/shopping_controller.dart';

class ProductAnalysisResultScreen extends StatelessWidget {
  final BabyProductScan scan;

  const ProductAnalysisResultScreen({super.key, required this.scan});

  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kSuccess = Color(0xFF4CAF50);
  static const kWarning = Color(0xFFF9A825);
  static const kError = Color(0xFFE57373);
  static const kCardRadius = 32.0;

  void _shareAnalysis() {
    final analysis = scan.analysis;
    final text = 'Analiza AI për produktin: ${analysis.productName}\n\n'
        'Vlerësimi: ${_getRatingText(analysis.rating)}\n'
        'Përmbledhja: ${analysis.summary}\n\n'
        'Zbuluar me ndihmën e AI në aplikacionin "Shtatzania Ime".';
    Share.share(text);
  }

  String _getRatingText(SafetyRating rating) {
    switch (rating) {
      case SafetyRating.safe:
        return '🟢 Zgjedhje e mirë';
      case SafetyRating.cautious:
        return '🟡 Kontrolloni detajet';
      case SafetyRating.attention:
        return '🔴 Kërkon vëmendje';
    }
  }

  @override
  Widget build(BuildContext context) {
    final analysis = scan.analysis;
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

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
          title: const Text(
            'Rezultati AI',
            style: TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -1.0),
          ),
          actions: [
            IconButton(
              onPressed: _shareAnalysis,
              icon: const Icon(Icons.share_outlined, color: kTextDark),
            ),
            Consumer<ShoppingController>(
              builder: (context, controller, child) {
                return IconButton(
                  onPressed: () => controller.toggleFavorite(scan.id, !scan.isFavorite),
                  icon: Icon(
                    scan.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: scan.isFavorite ? const Color(0xFFFFD54F) : kTextDark,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProductHero(scan),
              const SizedBox(height: 32),
              _buildSafetyBadge(analysis.rating),
              const SizedBox(height: 32),
              _buildAnalysisSection(analysis),
              const SizedBox(height: 40),
              _buildAddToListButton(context, analysis.productName, userId),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductHero(BabyProductScan scan) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 25, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          if (scan.imageUrl != null)
            Hero(
              tag: 'product_img_${scan.id}',
              child: Container(
                height: 180,
                width: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: kPrimary.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 8)),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.network(scan.imageUrl!, fit: BoxFit.cover),
                ),
              ),
            )
          else
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(color: kBackground, shape: BoxShape.circle),
              child: const Icon(Icons.shopping_bag_outlined, size: 50, color: kPrimary),
            ),
          const SizedBox(height: 24),
          Text(
            scan.analysis.productName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: kPrimary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              '${scan.analysis.category} • ${scan.analysis.recommendedAge}',
              style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyBadge(SafetyRating rating) {
    Color color;
    String text;
    IconData icon;

    switch (rating) {
      case SafetyRating.safe:
        color = kSuccess;
        text = 'Zgjedhje e Sigurt';
        icon = Icons.verified_user_rounded;
        break;
      case SafetyRating.cautious:
        color = kWarning;
        text = 'Kontrolloni Detajet';
        icon = Icons.info_rounded;
        break;
      case SafetyRating.attention:
        color = kError;
        text = 'Kërkon Vëmendje';
        icon = Icons.warning_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.2), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VLERËSIMI I SIGURISË',
                  style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2),
                ),
                Text(
                  text,
                  style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisSection(ProductAnalysis analysis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionCard('💡 Përmbledhja AI', analysis.summary, kPrimary),
        const SizedBox(height: 24),
        _buildListCard('✅ Pikat Pozitive', analysis.positivePoints, kSuccess, Icons.check_circle_rounded),
        const SizedBox(height: 24),
        _buildListCard('⚠️ Për t\'u kontrolluar', analysis.thingsToCheck, kWarning, Icons.error_rounded),
        const SizedBox(height: 24),
        _buildListCard('❓ Pyetje për Pediatrin', analysis.doctorQuestions, const Color(0xFF42A5F5), Icons.help_rounded),
      ],
    );
  }

  Widget _buildSectionCard(String title, String content, Color accentColor) {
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
          Text(
            title.toUpperCase(),
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: accentColor, letterSpacing: 1.2),
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: const TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF424242), fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildListCard(String title, List<String> items, Color color, IconData icon) {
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
          Text(
            title.toUpperCase(),
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: color, letterSpacing: 1.2),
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
                  child: Icon(icon, size: 12, color: color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF424242), fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildAddToListButton(BuildContext context, String name, String userId) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () {
          context.read<ShoppingController>().addShoppingItem(name, 'Të sapolindur', userId);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Produkti u shtua në listën e blerjeve!', style: TextStyle(fontWeight: FontWeight.w700)),
              behavior: SnackBarBehavior.floating,
              backgroundColor: kPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        },
        icon: const Icon(Icons.add_shopping_cart_rounded, color: kWhite, size: 24),
        label: const Text('SHTO NË LISTËN E BLERJEVE', style: TextStyle(color: kWhite, fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 0.5)),
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ),
      ),
    );
  }
}
