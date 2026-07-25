import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/shopping_controller.dart';
import 'product_analysis_result_screen.dart';
import 'shopping_list_screen.dart';
import 'scan_history_screen.dart';

class AIBabyShoppingMainScreen extends StatefulWidget {
  const AIBabyShoppingMainScreen({super.key});

  @override
  State<AIBabyShoppingMainScreen> createState() => _AIBabyShoppingMainScreenState();
}

class _AIBabyShoppingMainScreenState extends State<AIBabyShoppingMainScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _onScan(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source, imageQuality: 70);
    if (image == null) return;

    if (!mounted) return;
    
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final controller = context.read<ShoppingController>();
    
    // Show analysis screen or loading
    _showLoadingDialog();

    final result = await controller.analyzeProduct(
      file: File(image.path),
      userId: userId,
      language: 'sq', // Default to Albanian
    );

    if (mounted) Navigator.pop(context); // Close loading

    if (result != null && mounted) {
      // Show Interstitial Ad after completed action
      AdService().showInterstitialAd();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProductAnalysisResultScreen(scan: result),
        ),
      );
    } else if (controller.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gabim: ${controller.error}')),
      );
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: GlassCard(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: BabyTheme.primary),
              const SizedBox(height: 24),
              const Text(
                'AI po analizon produktin...',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Kjo mund të zgjasë pak sekonda',
                style: TextStyle(color: BabyTheme.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Shopping Assistant'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context, 
              MaterialPageRoute(builder: (_) => const ScanHistoryScreen())
            ),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 32),
            _buildScanSection(),
            const SizedBox(height: 32),
            _buildQuickLinks(),
            const SizedBox(height: 48),
            _buildDisclaimer(),
          ],
        ),
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bli më sigurt për bebin',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: BabyTheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Skanoni produktet për të marrë këshilla edukative nga AI mbi përbërësit dhe sigurinë.',
          style: TextStyle(fontSize: 15, color: BabyTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildScanSection() {
    return PremiumCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [BabyTheme.primary.withOpacity(0.1), BabyTheme.primary.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: const Icon(Icons.qr_code_scanner_rounded, size: 80, color: BabyTheme.primary),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _onScan(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
                  label: const Text('SKANO PRODUKTIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BabyTheme.primary,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _onScan(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('NGARKO NGA GALERIA'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickLinks() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: [
        _buildFeatureCard(
          'Listat e Blerjeve',
          Icons.shopping_bag_rounded,
          Colors.orange,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShoppingListScreen())),
        ),
        _buildFeatureCard(
          'Të preferuarat',
          Icons.star_rounded,
          Colors.amber,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanHistoryScreen(onlyFavorites: true))),
        ),
      ],
    );
  }

  Widget _buildFeatureCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return PremiumCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimer() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Colors.blue.shade50,
      child: const Column(
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.blue),
              SizedBox(width: 12),
              Text(
                'UDHËZIM EDUKATIV',
                style: TextStyle(fontWeight: FontWeight.w900, color: Colors.blue, fontSize: 12),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'Kjo analizë ofrohet nga AI për qëllime edukative. Nuk është një certifikim mjekësor apo sigurie. Gjithmonë lexoni etiketën dhe konsultohuni me pediatrin për ushqimin ose produktet e kujdesit të bebit.',
            style: TextStyle(fontSize: 12, height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
