import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/memory_book_controller.dart';
import '../../domain/entities/baby_memory.dart';
import 'add_baby_memory_screen.dart';
import 'generate_book_screen.dart';

class BabyMemoryBookScreen extends StatefulWidget {
  const BabyMemoryBookScreen({super.key});

  @override
  State<BabyMemoryBookScreen> createState() => _BabyMemoryBookScreenState();
}

class _BabyMemoryBookScreenState extends State<BabyMemoryBookScreen> {
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 32.0;

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<MemoryBookController>().loadMemories(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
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
        body: Consumer<MemoryBookController>(
          builder: (context, controller, child) {
            if (controller.isLoading && controller.memories.isEmpty) {
              return const Center(child: CircularProgressIndicator(color: kPrimary));
            }

            if (controller.memories.isEmpty && !controller.isLoading) {
              return _buildEmptyState(l10n);
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(l10n),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildWelcomeHeader(l10n),
                      const SizedBox(height: 24),
                      _buildHeaderStats(controller, l10n),
                      const SizedBox(height: 32),
                      if (controller.memories.isNotEmpty)
                        _buildLatestMemorySpotlight(controller.memories.first, l10n),
                      const SizedBox(height: 32),
                      _buildAIActionCard(userId, controller, l10n),
                      const SizedBox(height: 40),
                      _buildSectionLabel(l10n.memoryTimeline),
                      const SizedBox(height: 20),
                    ]),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final memory = controller.memories[index];
                        return _buildTimelineItem(memory, userId, index == controller.memories.length - 1, l10n);
                      },
                      childCount: controller.memories.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            );
          },
        ),
        floatingActionButton: _buildFAB(l10n),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildSliverAppBar(AppLocalizations l10n) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      backgroundColor: kBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Text(
        l10n.memoryBookTitle,
        style: const TextStyle(
          color: kTextDark,
          fontWeight: FontWeight.w900,
          fontSize: 26,
          letterSpacing: -1.2,
        ),
      ),
      centerTitle: false,
      actions: [
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddBabyMemoryScreen()),
          ),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kPrimary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add_rounded, color: kPrimary, size: 22),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildWelcomeHeader(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.helloMom(l10n.mom),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.memorySubTitle,
          style: TextStyle(fontSize: 15, color: kTextGrey, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
    );
  }

  Widget _buildHeaderStats(MemoryBookController controller, AppLocalizations l10n) {
    return Row(
      children: [
        _buildStatCard('${controller.memories.length}', l10n.memoriesLabel, Icons.auto_stories_rounded, kPrimary),
        const SizedBox(width: 16),
        _buildStatCard('${(controller.memories.length / 40 * 100).toInt()}%', l10n.progressLabel, Icons.auto_graph_rounded, const Color(0xFF42A5F5)),
      ],
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark)),
                  Text(label, style: TextStyle(fontSize: 11, color: kTextGrey, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLatestMemorySpotlight(BabyMemory memory, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel(l10n.lastMemoryLabel),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(kCardRadius),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 25, offset: const Offset(0, 10))],
          ),
          child: Column(
            children: [
              if (memory.mediaUrl != null)
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(kCardRadius)),
                  child: Image.network(memory.mediaUrl!, height: 180, width: double.infinity, fit: BoxFit.cover),
                ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(DateFormat('dd MMMM yyyy', l10n.localeName).format(memory.date), style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 11)),
                    const SizedBox(height: 8),
                    Text(memory.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark)),
                    const SizedBox(height: 8),
                    Text(memory.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: kTextGrey, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAIActionCard(String userId, MemoryBookController controller, AppLocalizations l10n) {
    final bool isBusy = controller.isLoading;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kPrimary, Color(0xFFFF85B3)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 25, offset: const Offset(0, 12))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isBusy
              ? null
              : () async {
                  final book = await controller.generateBook(userId, l10n.localeName);
                  if (book != null && mounted) {
                    AdService().showInterstitialAd();
                    Navigator.push(context, MaterialPageRoute(builder: (context) => GenerateBookScreen(book: book)));
                  }
                },
          borderRadius: BorderRadius.circular(kCardRadius),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: kWhite.withOpacity(0.2), borderRadius: BorderRadius.circular(100)),
                        child: Text(
                          isBusy ? l10n.processingStatus : l10n.aiStorytellerStatus,
                          style: const TextStyle(color: kWhite, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isBusy ? l10n.generatingStatus : l10n.generateAiBook,
                        style: const TextStyle(color: kWhite, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isBusy
                            ? l10n.aiGeneratingDescription
                            : l10n.aiGenerateDescription,
                        style: TextStyle(color: kWhite.withOpacity(0.9), fontSize: 14, height: 1.4),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(color: kWhite, shape: BoxShape.circle),
                  child: isBusy
                      ? const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
                        )
                      : const Icon(Icons.auto_awesome_rounded, color: kPrimary, size: 28),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineItem(BabyMemory memory, String userId, bool isLast, AppLocalizations l10n) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTimelineConnector(isLast),
          const SizedBox(width: 20),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: kWhite,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 6))],
              ),
              child: InkWell(
                onTap: () => _showMemoryOptions(memory, userId, l10n),
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      if (memory.mediaUrl != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(memory.mediaUrl!, width: 60, height: 60, fit: BoxFit.cover),
                        )
                      else
                        Container(
                          width: 60, height: 60,
                          decoration: BoxDecoration(color: kBackground, borderRadius: BorderRadius.circular(16)),
                          child: const Icon(Icons.favorite_rounded, color: kPrimary, size: 24),
                        ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(memory.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: kTextDark)),
                            const SizedBox(height: 4),
                            Text(DateFormat('dd MMM, yyyy', l10n.localeName).format(memory.date), style: TextStyle(color: kTextGrey, fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: kTextGrey),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineConnector(bool isLast) {
    return Column(
      children: [
        Container(
          width: 12, height: 12,
          decoration: BoxDecoration(color: kPrimary, shape: BoxShape.circle, border: Border.all(color: kWhite, width: 2)),
        ),
        if (!isLast)
          Expanded(child: Container(width: 2, color: kPrimary.withOpacity(0.1))),
      ],
    );
  }

  Widget _buildFAB(AppLocalizations l10n) {
    return FloatingActionButton.extended(
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddBabyMemoryScreen())),
      backgroundColor: kPrimary,
      elevation: 10,
      icon: const Icon(Icons.favorite_rounded, color: kWhite, size: 24),
      label: Text(l10n.addMemoryBtn, style: const TextStyle(color: kWhite, fontWeight: FontWeight.w900, letterSpacing: 1)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      color: kBackground,
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(color: kWhite, shape: BoxShape.circle, boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.05), blurRadius: 20)]),
              child: const Icon(Icons.auto_stories_rounded, size: 80, color: Color(0xFFF8DCE8)),
            ),
            const SizedBox(height: 40),
            Text(l10n.startBabyDiary, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5)),
            const SizedBox(height: 12),
            Text(l10n.babyDiaryDescription, textAlign: TextAlign.center, style: TextStyle(color: kTextGrey, fontSize: 16, height: 1.5)),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity, height: 64,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddBabyMemoryScreen())),
                style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: kWhite, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)), elevation: 8),
                child: Text(l10n.addFirstMemoryBtn, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMemoryOptions(BabyMemory memory, String userId, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(color: kWhite, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(100))),
            const SizedBox(height: 32),
            ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: kPrimary.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.ios_share_rounded, color: kPrimary, size: 20)),
              title: Text(l10n.shareMemory, style: const TextStyle(fontWeight: FontWeight.w800, color: kTextDark)),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle), child: Icon(Icons.delete_outline_rounded, color: Colors.red.shade300, size: 20)),
              title: Text(l10n.deleteMemory, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFE57373))),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context, memory, userId, l10n);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, BabyMemory memory, String userId, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(l10n.deleteMemory, style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text(l10n.deleteMemoryConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel, style: const TextStyle(color: kTextGrey, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () {
              context.read<MemoryBookController>().deleteMemory(memory.id, userId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.memoryDeletedSuccess), behavior: SnackBarBehavior.floating),
              );
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
