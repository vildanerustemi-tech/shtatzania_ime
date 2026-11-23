import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/baby_memory_book.dart';
import '../../domain/entities/baby_memory.dart';

class GenerateBookScreen extends StatefulWidget {
  final BabyMemoryBook book;

  const GenerateBookScreen({super.key, required this.book});

  @override
  State<GenerateBookScreen> createState() => _GenerateBookScreenState();
}

class _GenerateBookScreenState extends State<GenerateBookScreen> {
  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 32.0;

  void _shareBook(AppLocalizations l10n) {
    final text = l10n.memoryBookShareText(widget.book.title, widget.book.generatedStory);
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
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildSliverAppBar(l10n),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 60),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBookCover(l10n),
                    const SizedBox(height: 48),
                    _buildSectionHeader(l10n.lifeStoryTitle, Icons.auto_awesome_rounded),
                    const SizedBox(height: 20),
                    _buildStoryCard(),
                    const SizedBox(height: 48),
                    _buildSectionHeader(l10n.memoryChaptersTitle, Icons.collections_bookmark_rounded),
                    const SizedBox(height: 20),
                    _buildChapterGrid(l10n),
                    const SizedBox(height: 48),
                    _buildExportSection(l10n),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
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
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        l10n.memoryBookAiTitle,
        style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5),
      ),
      actions: [
        IconButton(
          onPressed: () => _shareBook(l10n),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: kPrimary.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.ios_share_rounded, color: kPrimary, size: 20),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: kPrimary, size: 18),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: kPrimary,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildBookCover(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).languageCode;

    return Center(
      child: Hero(
        tag: 'book_cover',
        child: Container(
          width: double.infinity,
          height: 420,
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(kCardRadius),
            boxShadow: [
              BoxShadow(color: kPrimary.withOpacity(0.15), blurRadius: 40, offset: const Offset(0, 20)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(kCardRadius),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [kPrimary.withOpacity(0.2), kBackground, kPrimary.withOpacity(0.05)],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  left: 0,
                  right: 0,
                  child: Icon(Icons.auto_stories_rounded, size: 120, color: kPrimary.withOpacity(0.1)),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: const BoxDecoration(
                      color: kWhite,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.book.title.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: kTextDark,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: kPrimary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            l10n.createdByAiWithLove,
                            style: const TextStyle(
                              color: kPrimary,
                              fontWeight: FontWeight.w900,
                              fontSize: 10,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.creationDateLabel(DateFormat('dd MMMM, yyyy', locale).format(widget.book.createdAt)),
                          style: const TextStyle(color: kTextGrey, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStoryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.format_quote_rounded, color: kPrimary, size: 40),
          const SizedBox(height: 16),
          Text(
            widget.book.generatedStory,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              height: 1.8,
              color: Color(0xFF424242),
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChapterGrid(AppLocalizations l10n) {
    // Group memories by category as "Chapters"
    final Map<MemoryCategory, List<BabyMemory>> grouped = {};
    for (var m in widget.book.memories) {
      grouped.putIfAbsent(m.category, () => []).add(m);
    }

    return Column(
      children: grouped.entries.map((entry) {
        return _buildChapterCard(entry.key, entry.value, l10n);
      }).toList(),
    );
  }

  Widget _buildChapterCard(MemoryCategory category, List<BabyMemory> memories, AppLocalizations l10n) {
    final String label = _getCategoryLabel(category, l10n);
    final IconData icon = _getCategoryIcon(category);
    final Color color = _getCategoryColor(category);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: kTextDark),
          ),
          subtitle: Text(
            l10n.memoriesCount(memories.length),
            style: const TextStyle(color: kTextGrey, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          children: [
            SizedBox(
              height: 140,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: memories.length,
                itemBuilder: (context, index) {
                  final memory = memories[index];
                  return Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      image: memory.mediaUrl != null
                        ? DecorationImage(image: NetworkImage(memory.mediaUrl!), fit: BoxFit.cover)
                        : null,
                      color: kBackground,
                    ),
                    child: memory.mediaUrl == null
                      ? Center(child: Icon(icon, color: color.withOpacity(0.3)))
                      : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportSection(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: kTextDark,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.picture_as_pdf_rounded, color: kWhite, size: 40),
          const SizedBox(height: 16),
          Text(
            l10n.saveAsDocument,
            style: const TextStyle(color: kWhite, fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.exportPdfDesc,
            textAlign: TextAlign.center,
            style: TextStyle(color: kWhite.withOpacity(0.7), fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.exportComingSoon)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor: kWhite,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: Text(l10n.exportBookBtn, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }

  String _getCategoryLabel(MemoryCategory category, AppLocalizations l10n) {
    switch (category) {
      case MemoryCategory.pregnancy: return l10n.catPregnancy;
      case MemoryCategory.birth: return l10n.catBirth;
      case MemoryCategory.growth: return l10n.catGrowth;
      case MemoryCategory.milestone: return l10n.catMilestone;
      case MemoryCategory.family: return l10n.catFamily;
    }
  }

  IconData _getCategoryIcon(MemoryCategory category) {
    switch (category) {
      case MemoryCategory.pregnancy: return Icons.pregnant_woman_rounded;
      case MemoryCategory.birth: return Icons.child_friendly_rounded;
      case MemoryCategory.growth: return Icons.trending_up_rounded;
      case MemoryCategory.milestone: return Icons.stars_rounded;
      case MemoryCategory.family: return Icons.people_rounded;
    }
  }

  Color _getCategoryColor(MemoryCategory category) {
    switch (category) {
      case MemoryCategory.pregnancy: return const Color(0xFFFF5F9E);
      case MemoryCategory.birth: return const Color(0xFF42A5F5);
      case MemoryCategory.growth: return const Color(0xFF66BB6A);
      case MemoryCategory.milestone: return const Color(0xFFFFA726);
      case MemoryCategory.family: return const Color(0xFF7E57C2);
    }
  }
}
