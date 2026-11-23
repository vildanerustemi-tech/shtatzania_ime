import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import 'package:confetti/confetti.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/premium_achievement_widgets.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/shareable_milestone_card.dart';
import 'story_generator_screen.dart';
import 'package:shtatzania_ime_new/features/baby_memory_book/presentation/screens/add_baby_memory_screen.dart';

class AchievementDetailScreen extends StatefulWidget {
  final String title;
  final String originalTitle;
  final String description;
  final IconData icon;
  final bool isUnlocked;
  final String? unlockDate;
  final String category;
  final String categoryId;
  final String heroTag;

  const AchievementDetailScreen({
    super.key,
    required this.title,
    required this.originalTitle,
    required this.description,
    required this.icon,
    required this.isUnlocked,
    required this.category,
    required this.categoryId,
    required this.heroTag,
    this.unlockDate,
  });

  @override
  State<AchievementDetailScreen> createState() => _AchievementDetailScreenState();
}

class _AchievementDetailScreenState extends State<AchievementDetailScreen> {
  final BabyTrackerService _service = BabyTrackerService();
  final AdService _adService = AdService();
  final ScreenshotController _screenshotController = ScreenshotController();
  late ConfettiController _confettiController;
  bool _isExporting = false;

  bool get _english => Localizations.localeOf(context).languageCode == 'en';
  String _t(String sq, String en) => _english ? en : sq;

  // Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kTextDark = Color(0xFF2D3142);
  static const kGold = Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    if (widget.isUnlocked) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _confettiController.play();
      });
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _handleImageAction(String babyName, bool isSaveOnly) async {
    setState(() => _isExporting = true);

    try {
      final Uint8List? imageBytes = await _screenshotController.captureFromWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1080, 1920)),
          child: Material(
            type: MaterialType.transparency,
            child: ShareableMilestoneCard(
              babyName: babyName,
              milestoneTitle: widget.title,
              date: DateTime.now(),
              category: widget.categoryId,
            ),
          ),
        ),
      );

      if (imageBytes != null) {
        final directory = await getTemporaryDirectory();
        final path = '${directory.path}/achievement_${DateTime.now().millisecondsSinceEpoch}.png';
        final imageFile = File(path);
        await imageFile.writeAsBytes(imageBytes);

        if (isSaveOnly) {
          await Gal.putImage(path);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_t('Trofeu u ruajt në galeri! ✨', 'Achievement saved to gallery! ✨')),
                backgroundColor: const Color(0xFF4CAF50),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            );
          }
        } else {
          final box = context.findRenderObject() as RenderBox?;
          await Share.shareXFiles(
            [XFile(path)],
            text: _t('Shikoni arritjen e re të bebit tim! 🎉 #ShtatzaniaIme', 'Look at my baby’s new milestone! 🎉 #ShtatzaniaIme'),
            sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_t('Gabim', 'Error')}: ${e.toString()}')));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _toggleAchievement(bool val) async {
    // Find if entry already exists to get its ID
    final milestones = await _service.getMilestones().first;
    final existing = milestones.firstWhere(
          (m) => m.title == widget.originalTitle,
      orElse: () => MilestoneEntry(id: '', title: widget.originalTitle, category: widget.categoryId),
    );

    final updated = MilestoneEntry(
      id: existing.id,
      title: widget.originalTitle,
      category: widget.categoryId,
      isCompleted: val,
      date: val ? DateTime.now() : null,
      aiStory: existing.aiStory,
    );

    if (existing.id.isEmpty) {
      await _service.addMilestone(updated);
    } else {
      await _service.updateMilestone(updated);
    }

    if (val) {
      _confettiController.play();
      _adService.showInterstitialAd();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t('Urime! Arritja u zhbllokua! 🏆', 'Congratulations! Achievement unlocked! 🏆')),
            backgroundColor: const Color(0xFF4CAF50),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
        // Refresh state
        Navigator.pop(context);
      }
    } else {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: kBackground,
        body: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildAppBar(context),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        _buildBadgeShowcase(),
                        const SizedBox(height: 40),
                        _buildAchievementInfo(),
                        const SizedBox(height: 32),
                        _buildStatusCard(),
                        const SizedBox(height: 32),
                        _buildMilestoneDetails(),
                        const SizedBox(height: 40),
                        if (widget.isUnlocked) _buildActionSection(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_isExporting)
              Container(
                color: Colors.black45,
                child: const Center(child: CircularProgressIndicator(color: Colors.white)),
              ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [kPrimary, kGold, Colors.blue, Colors.purple],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: Colors.white,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      actions: [
        if (widget.isUnlocked)
          IconButton(
            icon: const Icon(Icons.share_outlined, color: kTextDark),
            onPressed: () => _handleImageAction("Bebi", false),
          ),
        const SizedBox(width: 8),
      ],
      pinned: true,
    );
  }

  Widget _buildBadgeShowcase() {
    return Center(
      child: Column(
        children: [
          AchievementBadge(
            icon: widget.icon,
            isUnlocked: widget.isUnlocked,
            size: 160,
            heroTag: widget.heroTag,
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: widget.isUnlocked ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: widget.isUnlocked ? const Color(0xFF4CAF50).withOpacity(0.2) : Colors.black.withOpacity(0.05),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.isUnlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
                  size: 18,
                  color: widget.isUnlocked ? const Color(0xFF4CAF50) : Colors.grey.shade600,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.isUnlocked ? _t('TROFE I FITUAR', 'ACHIEVEMENT UNLOCKED') : _t('AKOMA I KYÇUR', 'STILL LOCKED'),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: widget.isUnlocked ? const Color(0xFF4CAF50) : Colors.grey.shade600,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementInfo() {
    return Column(
      children: [
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: kTextDark,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            widget.description,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 16,
              color: const Color(0xFF6B7280),
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isUnlocked ? _t('Statusi: Arritur ✨', 'Status: Achieved ✨') : _t('Statusi: Në Proces...', 'Status: In Progress...'),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: kTextDark),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.isUnlocked
                      ? _t('Ky moment është ruajtur në koleksion.', 'This milestone has been saved to your collection.')
                      : _t('Vazhdoni të ndiqni rritjen e bebit.', 'Keep tracking your baby’s growth.'),
                  style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: widget.isUnlocked,
            activeColor: kPrimary,
            onChanged: (val) => _toggleAchievement(val),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneDetails() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow(Icons.category_rounded, _t('Kategoria', 'Category'), widget.category),
          const Divider(height: 40, color: Color(0xFFFFF7FA)),
          _buildDetailRow(
            Icons.calendar_today_rounded,
            _t('Data e Fitores', 'Date Achieved'),
            widget.unlockDate ?? _t('Në pritje...', 'Pending...'),
          ),
          const Divider(height: 40, color: Color(0xFFFFF7FA)),
          _buildDetailRow(
            Icons.auto_fix_high_rounded,
            _t('Lloji i Trofeut', 'Achievement Type'),
            _t('Ekskluziv Premium', 'Premium Exclusive'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: kPrimary.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 22, color: kPrimary),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF6B7280),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: kTextDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionSection() {
    return Column(
      children: [
        _buildLuxuryButton(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => StoryGeneratorScreen(
                  title: widget.originalTitle,
                  category: widget.categoryId,
                  babyName: "Bebi",
                  date: DateTime.now(),
                ),
              ),
            );
          },
          icon: Icons.auto_awesome_rounded,
          label: _t('KRIJO STORY PREMIUM ✨', 'CREATE PREMIUM STORY ✨'),
          isPrimary: true,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildLuxuryButton(
                onTap: () => _handleImageAction("Bebi", false),
                icon: Icons.share_rounded,
                label: _t('SHPËRNDAJE', 'SHARE'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildLuxuryButton(
                onTap: () => _handleImageAction("Bebi", true),
                icon: Icons.save_alt_rounded,
                label: _t('RUAJ', 'SAVE'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildLuxuryButton(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddBabyMemoryScreen()),
            );
          },
          icon: Icons.book_rounded,
          label: _t('SHTO NË LIBRIN E KUJTIMEVE', 'ADD TO MEMORY BOOK'),
        ),
      ],
    );
  }

  Widget _buildLuxuryButton({required VoidCallback onTap, required IconData icon, required String label, bool isPrimary = false}) {
    return Container(
      height: 64,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: isPrimary ? [BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))] : [],
      ),
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: isPrimary ? Colors.white : kPrimary, size: 22),
        label: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 14,
            color: isPrimary ? Colors.white : kPrimary,
            letterSpacing: 1.2,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? kPrimary : Colors.white,
          foregroundColor: isPrimary ? Colors.white : kPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: isPrimary ? BorderSide.none : const BorderSide(color: kPrimary, width: 1.5),
          ),
        ),
      ),
    );
  }
}
