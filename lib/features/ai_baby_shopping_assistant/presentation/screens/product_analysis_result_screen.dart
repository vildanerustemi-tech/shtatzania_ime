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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rezultati i Analizës'),
        actions: [
          IconButton(
            onPressed: _shareAnalysis,
            icon: const Icon(Icons.share_rounded),
          ),
          Consumer<ShoppingController>(
            builder: (context, controller, child) {
              return IconButton(
                onPressed: () => controller.toggleFavorite(scan.id, !scan.isFavorite),
                icon: Icon(
                  scan.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: scan.isFavorite ? Colors.amber : null,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (scan.imageUrl != null)
              Center(
                child: Container(
                  height: 200,
                  width: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: BabyTheme.premiumShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.network(scan.imageUrl!, fit: BoxFit.cover),
                  ),
                ),
              ),
            const SizedBox(height: 32),
            _buildMainInfo(analysis),
            const SizedBox(height: 24),
            _buildRatingCard(analysis.rating),
            const SizedBox(height: 24),
            _buildSection('💡 Përmbledhja AI', analysis.summary),
            const SizedBox(height: 24),
            _buildListSection('✅ Pikat Pozitive', analysis.positivePoints, Colors.green),
            const SizedBox(height: 24),
            _buildListSection('⚠️ Për t\'u kontrolluar', analysis.thingsToCheck, Colors.orange),
            const SizedBox(height: 24),
            _buildListSection('❓ Pyetje për Pediatrin', analysis.doctorQuestions, Colors.blue),
            const SizedBox(height: 40),
            _buildAddToListButton(context, analysis.productName, userId),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMainInfo(ProductAnalysis analysis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          analysis.productName,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          '${analysis.category} • Mosha: ${analysis.recommendedAge}',
          style: TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildRatingCard(SafetyRating rating) {
    Color color;
    String text;
    IconData icon;

    switch (rating) {
      case SafetyRating.safe:
        color = Colors.green;
        text = 'Zgjedhje e mirë';
        icon = Icons.check_circle_rounded;
        break;
      case SafetyRating.cautious:
        color = Colors.orange;
        text = 'Kontrolloni detajet';
        icon = Icons.info_rounded;
        break;
      case SafetyRating.attention:
        color = Colors.red;
        text = 'Kërkon vëmendje';
        icon = Icons.warning_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 16),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text(content, style: const TextStyle(fontSize: 15, height: 1.5)),
      ],
    );
  }

  Widget _buildListSection(String title, List<String> items, Color color) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.brightness_1, size: 8, color: color,).paddingOnly(top: 6, right: 12),
              Expanded(child: Text(item, style: const TextStyle(fontSize: 14, height: 1.4))),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildAddToListButton(BuildContext context, String name, String userId) {
    return ElevatedButton.icon(
      onPressed: () {
        context.read<ShoppingController>().addShoppingItem(name, 'Të sapolindur', userId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produkti u shtua në listën e blerjeve!')),
        );
      },
      icon: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white),
      label: const Text('SHTO NË LISTËN E BLERJEVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: BabyTheme.primary,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}

extension on Widget {
  Widget paddingOnly({double top = 0, double right = 0}) => Padding(
    padding: EdgeInsets.only(top: top, right: right),
    child: this,
  );
}
