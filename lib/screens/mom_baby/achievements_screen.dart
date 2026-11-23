import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/widgets/premium_achievement_widgets.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'achievement_detail_screen.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  final BabyTrackerService _service = BabyTrackerService();
  String _selectedCategory = 'Të gjitha';

  bool get _english => Localizations.localeOf(context).languageCode == 'en';
  String _t(String sq, String en) => _english ? en : sq;

  static const Map<String, String> _englishTitles = {
    'Buzëqeshja e parë': 'First smile',
    'Kontrolli i kokës': 'Head control',
    'Rrotullimi': 'Rolling over',
    'Qëndrimi ulur': 'Sitting up',
    'Zvarritja': 'Crawling',
    'Pinceta (kapja)': 'Pincer grasp',
    'Ecja me ndihmë': 'Walking with support',
    'Fjalët e para': 'First words',
    'Hapat e parë': 'First steps',
  };
  static const Map<String, String> _englishDescriptions = {
    'Buzëqeshja e parë': 'The moment your world lit up with a smile for the first time.',
    'Kontrolli i kokës': 'A big step toward your baby’s independence and physical strength.',
    'Rrotullimi': 'Your baby is starting to explore the space around them by rolling over.',
    'Qëndrimi ulur': 'A new perspective on the world from a sitting position.',
    'Zvarritja': 'Nothing can stop your baby now that they are starting to move!',
    'Pinceta (kapja)': 'Precision and coordination are developing beautifully as your baby grasps objects.',
    'Ecja me ndihmë': 'Hand in hand toward new adventures and first supported steps.',
    'Fjalët e para': 'The magical moment your baby’s voice found meaning in their first words.',
    'Hapat e parë': 'A milestone you will remember forever: those first independent steps.',
  };
  String _displayTitle(String title) => _english ? (_englishTitles[title] ?? title) : title;
  String _displayDescription(Map<String, dynamic> meta) => _english
      ? (_englishDescriptions[meta['title']] ?? meta['desc'] as String)
      : meta['desc'] as String;
  String _displayCategory(String label) {
    const translations = {
      'Të gjitha': 'All', 'Zhvillimi': 'Development',
      'Sociale': 'Social', 'Fjalët': 'Words', 'Kujtimet': 'Memories',
    };
    return _english ? (translations[label] ?? label) : label;
  }
  String _formatDate(DateTime date, {bool long = false}) => DateFormat(
    long ? 'dd MMMM yyyy' : 'dd MMM yyyy',
    _english ? 'en' : 'sq',
  ).format(date);

  // Design Palette
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kTextDark = Color(0xFF2D3142);
  static const kGold = Color(0xFFD4AF37);

  final List<Map<String, dynamic>> _categories = [
    {'label': 'Të gjitha', 'icon': Icons.grid_view_rounded, 'id': 'all'},
    {'label': 'Zhvillimi', 'icon': Icons.child_care_rounded, 'id': 'motor'},
    {'label': 'Sociale', 'icon': Icons.favorite_rounded, 'id': 'social'},
    {'label': 'Fjalët', 'icon': Icons.forum_rounded, 'id': 'language'},
    {'label': 'Kujtimet', 'icon': Icons.auto_awesome_rounded, 'id': 'memories'},
  ];

  final List<Map<String, dynamic>> _achievementsMetadata = [
    {'title': 'Buzëqeshja e parë', 'cat': 'social', 'icon': Icons.sentiment_very_satisfied_rounded, 'desc': 'Ky është momenti kur bota juaj u ndriçua për herë të parë me një buzëqeshje.'},
    {'title': 'Kontrolli i kokës', 'cat': 'motor', 'icon': Icons.accessibility_new_rounded, 'desc': 'Një hap i madh drejt pavarësisë dhe forcës fizike të bebit.'},
    {'title': 'Rrotullimi', 'cat': 'motor', 'icon': Icons.autorenew_rounded, 'desc': 'Bebi po fillon të eksplorojë hapësirën rreth tij duke u rrotulluar.'},
    {'title': 'Qëndrimi ulur', 'cat': 'motor', 'icon': Icons.chair_alt_rounded, 'desc': 'Një perspektivë e re mbi botën që e rrethon nga pozicioni ulur.'},
    {'title': 'Zvarritja', 'cat': 'motor', 'icon': Icons.double_arrow_rounded, 'desc': 'Asgjë nuk mund ta ndalojë bebin tani që po fillon të lëvizë!'},
    {'title': 'Pinceta (kapja)', 'cat': 'motor', 'icon': Icons.ads_click_rounded, 'desc': 'Saktësia dhe koordinimi po zhvillohen mrekullueshëm me kapjen e objekteve.'},
    {'title': 'Ecja me ndihmë', 'cat': 'motor', 'icon': Icons.support_rounded, 'desc': 'Dorë për dore drejt aventurave të reja dhe hapave të parë me mbështetje.'},
    {'title': 'Fjalët e para', 'cat': 'language', 'icon': Icons.record_voice_over_rounded, 'desc': 'Momenti magjik kur zëri i bebit mori kuptim me fjalët e para.'},
    {'title': 'Hapat e parë', 'cat': 'motor', 'icon': Icons.directions_walk_rounded, 'desc': 'Një moment historik që do ta mbani mend përgjithmonë: ecja e parë vetëm.'},
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: kBackground,
        body: StreamBuilder<List<MilestoneEntry>>(
          stream: _service.getMilestones(),
          builder: (context, snapshot) {
            final milestones = snapshot.data ?? [];
            final completedCount = milestones.where((m) => m.isCompleted).length;
            final totalCount = _achievementsMetadata.length;
            final progress = totalCount > 0 ? completedCount / totalCount : 0.0;

            MilestoneEntry? latest;
            if (milestones.any((m) => m.isCompleted && m.date != null)) {
              final unlockedList = milestones.where((m) => m.isCompleted && m.date != null).toList()
                ..sort((a, b) => b.date!.compareTo(a.date!));
              if (unlockedList.isNotEmpty) latest = unlockedList.first;
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AchievementProgressCard(
                          completed: completedCount,
                          total: totalCount,
                          percentage: progress,
                        ),
                        const SizedBox(height: 40),
                        if (latest != null) ...[
                          _buildSectionHeader(_t('ARRITJA E FUNDIT', 'LATEST ACHIEVEMENT')),
                          const SizedBox(height: 16),
                          _buildLatestHero(latest),
                          const SizedBox(height: 40),
                        ],
                        _buildSectionHeader(_t('KATEGORITË E TROFEVE', 'TROPHY CATEGORIES')),
                        const SizedBox(height: 16),
                        _buildCategorySelector(),
                        const SizedBox(height: 40),
                        _buildSectionHeader(_t('KOLEKSIONI YT', 'YOUR COLLECTION')),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (snapshot.connectionState == ConnectionState.waiting)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) => const AchievementShimmer(),
                        childCount: 5,
                      ),
                    ),
                  )
                else
                  _buildAchievementsList(milestones),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 220.0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: kBackground,
      surfaceTintColor: Colors.white,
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
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [kPrimary.withOpacity(0.12), kBackground],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -40,
                top: 20,
                child: Icon(Icons.stars_rounded, size: 240, color: kGold.withOpacity(0.06)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: kGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: kGold.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.workspace_premium_rounded, color: kGold, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            _t('TROFETË E BEBIT', 'BABY TROPHIES'),
                            style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w900, color: kGold, letterSpacing: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _t('Koleksioni i\nArritjeve', 'Achievement\nCollection'),
                      style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -1.5, height: 1.1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 2),
    );
  }

  Widget _buildLatestHero(MilestoneEntry latest) {
    final meta = _achievementsMetadata.firstWhere((m) => m['title'] == latest.title, orElse: () => _achievementsMetadata.first);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(color: kGold.withOpacity(0.15), blurRadius: 35, offset: const Offset(0, 15)),
        ],
        border: Border.all(color: kGold.withOpacity(0.1), width: 2),
      ),
      child: Row(
        children: [
          AchievementBadge(
            icon: meta['icon'],
            isUnlocked: true,
            size: 80,
            heroTag: 'latest_achievement_hero',
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_displayTitle(meta['title'] as String), style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark)),
                const SizedBox(height: 6),
                Text(
                  _formatDate(latest.date!, long: true),
                  style: GoogleFonts.inter(fontSize: 15, color: kPrimary, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => _navigateToDetail(meta, true, latest.date),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGold.withOpacity(0.1),
                    foregroundColor: kGold,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                    minimumSize: const Size(0, 40),
                  ),
                  child: Text(_t('SHIKO PREMIËN', 'VIEW AWARD'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _categories.map((cat) {
          return AchievementCategoryChip(
            label: _displayCategory(cat['label'] as String),
            icon: cat['icon'],
            isSelected: _selectedCategory == cat['label'],
            onTap: () => setState(() => _selectedCategory = cat['label']),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAchievementsList(List<MilestoneEntry> milestones) {
    var filteredMetadata = _achievementsMetadata;
    if (_selectedCategory != 'Të gjitha') {
      final catId = _categories.firstWhere((c) => c['label'] == _selectedCategory)['id'];
      filteredMetadata = _achievementsMetadata.where((m) => m['cat'] == catId).toList();
    }

    if (filteredMetadata.isEmpty) {
      return SliverFillRemaining(
        child: PremiumEmptyState(
          title: _t('Së shpejti...', 'Coming soon...'),
          subtitle: _t('Vazhdoni të festoni çdo moment të rritjes së bebit tuaj ❤️', 'Keep celebrating every moment of your baby’s growth ❤️'),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final meta = filteredMetadata[index];
            final entry = milestones.firstWhere(
                  (m) => m.title == meta['title'],
              orElse: () => MilestoneEntry(id: '', title: meta['title'], category: meta['cat']),
            );

            double mockProgress = entry.isCompleted ? 1.0 : (index / (filteredMetadata.length * 2));

            return PremiumAchievementCard(
              title: _displayTitle(meta['title'] as String),
              description: _displayDescription(meta),
              icon: meta['icon'],
              isUnlocked: entry.isCompleted,
              unlockDate: entry.isCompleted && entry.date != null
                  ? _formatDate(entry.date!)
                  : null,
              progress: mockProgress,
              heroTag: 'achievement_${meta['title']}',
              onTap: () => _navigateToDetail(meta, entry.isCompleted, entry.date),
            );
          },
          childCount: filteredMetadata.length,
        ),
      ),
    );
  }

  void _navigateToDetail(Map<String, dynamic> meta, bool isUnlocked, DateTime? date) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AchievementDetailScreen(
          title: _displayTitle(meta['title'] as String),
          originalTitle: meta['title'] as String,
          description: _displayDescription(meta),
          icon: meta['icon'],
          isUnlocked: isUnlocked,
          unlockDate: isUnlocked && date != null
              ? _formatDate(date, long: true)
              : null,
          category: _displayCategory(_categories.firstWhere((c) => c['id'] == meta['cat'])['label'] as String),
          categoryId: meta['cat'],
          heroTag: 'achievement_${meta['title']}',
        ),
      ),
    );
  }
}
