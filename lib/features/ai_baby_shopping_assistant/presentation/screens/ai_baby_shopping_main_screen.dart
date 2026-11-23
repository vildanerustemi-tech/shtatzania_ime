import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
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

  // Premium Color Palette
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kCardRadius = 28.0;

  Future<void> _onScan(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source, imageQuality: 70);
    if (image == null) return;

    if (!mounted) return;

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final controller = context.read<ShoppingController>();
    final l10n = AppLocalizations.of(context)!;

    _showLoadingDialog();

    final result = await controller.analyzeProduct(
      file: File(image.path),
      userId: userId,
      language: l10n.localeName,
    );

    if (mounted) Navigator.pop(context);

    if (result != null && mounted) {
      AdService().showInterstitialAd();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProductAnalysisResultScreen(scan: result),
        ),
      );
    } else if (controller.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.errorGeneric(controller.error ?? '')),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _showLoadingDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(kCardRadius),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
              const SizedBox(height: 24),
              Text(
                l10n.shoppingAnalyzingProduct,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: kTextDark, decoration: TextDecoration.none),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.shoppingProcessingTimeDesc,
                style: const TextStyle(color: kTextGrey, fontSize: 12, fontWeight: FontWeight.w500, decoration: TextDecoration.none),
              ),
            ],
          ),
        ),
      ),
    );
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
          title: Text(
            l10n.shoppingAssistant,
            style: const TextStyle(
              color: kTextDark,
              fontWeight: FontWeight.w900,
              fontSize: 28,
              letterSpacing: -1.0,
            ),
          ),
          centerTitle: false,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScanHistoryScreen())
                ),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kPrimary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.history_rounded, color: kPrimary, size: 24),
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeHeader(l10n),
              const SizedBox(height: 32),
              _buildActionCards(l10n),
              const SizedBox(height: 40),
              _buildSectionTitle(l10n.shoppingManagePurchases),
              const SizedBox(height: 20),
              _buildQuickLinks(l10n),
              const SizedBox(height: 40),
              _buildDisclaimer(l10n),
              const SizedBox(height: 60),
            ],
          ),
        ),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildWelcomeHeader(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.shopMoreSafely,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.shoppingSafetySubtitle,
          style: const TextStyle(fontSize: 15, color: Color(0xFF757575), fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildActionCards(AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: _buildMainActionCard(
            l10n.scanAction,
            l10n.shoppingProductLabel,
            Icons.camera_alt_rounded,
            kPrimary,
            () => _onScan(ImageSource.camera),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMainActionCard(
            l10n.shoppingUploadAction,
            l10n.shoppingFromGallery,
            Icons.photo_library_rounded,
            const Color(0xFF5C6BC0),
            () => _onScan(ImageSource.gallery),
          ),
        ),
      ],
    );
  }

  Widget _buildMainActionCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(kCardRadius),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 32),
                ),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kTextGrey),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
    );
  }

  Widget _buildQuickLinks(AppLocalizations l10n) {
    return Column(
      children: [
        _buildListLink(
          l10n.shoppingMyList,
          l10n.shoppingOrganizeNeedsDesc,
          Icons.shopping_bag_rounded,
          const Color(0xFFFFA726),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShoppingListScreen())),
        ),
        const SizedBox(height: 16),
        _buildListLink(
          l10n.shoppingFavoriteProducts,
          l10n.shoppingSavedScansDesc,
          Icons.star_rounded,
          const Color(0xFFFFD54F),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanHistoryScreen(onlyFavorites: true))),
        ),
      ],
    );
  }

  Widget _buildListLink(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(kCardRadius),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: kTextDark),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 13, color: kTextGrey, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDisclaimer(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: Color(0xFF1976D2), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.educationalGuidance,
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1976D2), fontSize: 12, letterSpacing: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.shoppingAiDisclaimerDesc,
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
