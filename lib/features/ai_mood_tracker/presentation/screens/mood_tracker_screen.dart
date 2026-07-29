import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/screens/ai/ai_assistant_screen.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/mood_entry.dart';
import '../controllers/mood_controller.dart';
import '../widgets/mood_chart_widget.dart';
import 'mood_check_in_screen.dart';

class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen> {
  // Premium Wellbeing Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  
  // Wellness Accents
  static const kSoftLavender = Color(0xFFE1BEE7);
  static const kSoftMint = Color(0xFFC8E6C9);
  static const kSoftPeach = Color(0xFFFFE0B2);
  
  static const kCardRadius = 32.0;

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<MoodController>().loadEntries(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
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
        body: Consumer<MoodController>(
          builder: (context, controller, child) {
            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeader(),
                      const SizedBox(height: 28),
                      if (controller.entries.isNotEmpty)
                        _buildMainWellnessCard(controller.entries.first)
                      else
                        _buildEmptyDashboard(),
                      const SizedBox(height: 32),
                      _buildSectionLabel('VEPRIMET E SHPEJTA'),
                      const SizedBox(height: 16),
                      _buildQuickActions(),
                      const SizedBox(height: 32),
                      _buildSectionLabel('ECURIA JUAJ'),
                      const SizedBox(height: 16),
                      MoodChartWidget(entries: controller.entries),
                      const SizedBox(height: 32),
                      _buildDailyMotivation(),
                      const SizedBox(height: 32),
                      _buildSectionLabel('HISTORIA & MBËSHTETJA AI'),
                      const SizedBox(height: 16),
                      if (controller.entries.isEmpty)
                        _buildEmptyHistory()
                    ]),
                  ),
                ),
                if (controller.entries.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildWellnessTimelineItem(controller.entries[index]),
                        childCount: controller.entries.length,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            );
          },
        ),
        floatingActionButton: _buildCheckInFAB(),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      backgroundColor: kBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: const Text(
        'Wellbeing AI',
        style: TextStyle(
          color: kTextDark,
          fontWeight: FontWeight.w900,
          fontSize: 26,
          letterSpacing: -1.2,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AIAssistantScreen())),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kPrimary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded, color: kPrimary, size: 22),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mirëmëngjes, mami',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 4),
        Text(
          'Si ndihet shpirti juaj sot?',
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

  Widget _buildMainWellnessCard(MoodEntry entry) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [kPrimary, kPrimary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 25, offset: const Offset(0, 12)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(Icons.favorite_rounded, size: 150, color: kWhite.withOpacity(0.1)),
          ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kWhite.withOpacity(0.2), 
                        shape: BoxShape.circle,
                      ),
                      child: Text(_getEmojiForMood(entry.mood), style: const TextStyle(fontSize: 32)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DISPONIMI I FUNDIT',
                            style: TextStyle(color: kWhite.withOpacity(0.8), fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1.2),
                          ),
                          Text(
                            _getMoodName(entry.mood),
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kWhite, letterSpacing: -0.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (entry.aiResponse != null) ...[
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: kWhite.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: kWhite, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            entry.aiResponse!,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: kWhite, fontSize: 13, fontWeight: FontWeight.w600, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        _buildActionItem('Bisedo', Icons.psychology_rounded, const Color(0xFF42A5F5)),
        const SizedBox(width: 16),
        _buildActionItem('Meditim', Icons.spa_rounded, const Color(0xFF66BB6A)),
        const SizedBox(width: 16),
        _buildActionItem('Ditari', Icons.edit_note_rounded, const Color(0xFFFFA726)),
      ],
    );
  }

  Widget _buildActionItem(String title, IconData icon, Color color) {
    return Expanded(
      child: Material(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () {
            if (title == 'Bisedo') {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AIAssistantScreen()));
            }
          },
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: kTextDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDailyMotivation() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: kSoftPeach, shape: BoxShape.circle),
                child: const Icon(Icons.wb_sunny_rounded, color: Color(0xFFE64A19), size: 18),
              ),
              const SizedBox(width: 12),
              const Text(
                'MOMENT MOTIVUES',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Color(0xFFE64A19), letterSpacing: 1.2),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Ju jeni duke krijuar një mrekulli çdo sekondë. Mos harroni të merrni 5 minuta për të falënderuar trupin tuaj sot.',
            style: TextStyle(fontSize: 15, height: 1.6, color: kTextDark, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildWellnessTimelineItem(MoodEntry entry) {
    final moodColor = _getColorForMood(entry.mood);
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(_getEmojiForMood(entry.mood), style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('dd MMMM, HH:mm', 'sq').format(entry.createdAt),
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: kTextDark),
                            ),
                            Text(
                              'Java ${entry.pregnancyWeek}',
                              style: TextStyle(color: kTextGrey, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ],
                    ),
                    _buildMoodBadge(entry.mood),
                  ],
                ),
                if (entry.notes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    entry.notes,
                    style: TextStyle(fontSize: 14, color: kTextDark.withOpacity(0.8), height: 1.5, fontWeight: FontWeight.w500, fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          ),
          if (entry.aiResponse != null)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: moodColor.withOpacity(0.05),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded, color: moodColor, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'PËRGJIGJJA E ASISTENTIT AI',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10, color: moodColor, letterSpacing: 1.2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    entry.aiResponse!,
                    style: TextStyle(fontSize: 13, height: 1.5, color: kTextDark.withOpacity(0.9), fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMoodBadge(MoodType mood) {
    final color = _getColorForMood(mood);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        _getMoodName(mood).toUpperCase(),
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildCheckInFAB() {
    return Hero(
      tag: 'fab_mood',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          boxShadow: [
            BoxShadow(
              color: kPrimary.withOpacity(0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          heroTag: null, // shto këtë
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                const MoodCheckInScreen(pregnancyWeek: 24),
              ),
            );

            if (result == true) {
              AdService().showInterstitialAd();
            }
          },
          backgroundColor: kPrimary,
          elevation: 0,
          icon: const Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 28,
          ),
          label: const Text(
            'CHECK-IN',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyDashboard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.05), blurRadius: 20)],
      ),
      child: Column(
        children: [
          const Icon(Icons.spa_rounded, size: 64, color: kSoftLavender),
          const SizedBox(height: 24),
          const Text(
            'Fillo rrugëtimin tënd',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark),
          ),
          const SizedBox(height: 12),
          Text(
            'Gjurmoni disponimin tuaj për të marrë mbështetje emocionale nga AI.',
            textAlign: TextAlign.center,
            style: TextStyle(color: kTextGrey, fontSize: 14, fontWeight: FontWeight.w500, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text('Nuk ka të dhëna ende.', style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w600)),
      ),
    );
  }

  String _getEmojiForMood(MoodType mood) {
    switch (mood) {
      case MoodType.happy: return '😊';
      case MoodType.good: return '🙂';
      case MoodType.neutral: return '😐';
      case MoodType.sad: return '😔';
      case MoodType.anxious: return '😟';
      case MoodType.overwhelmed: return '😫';
    }
  }

  String _getMoodName(MoodType mood) {
    switch (mood) {
      case MoodType.happy: return 'Shumë mirë';
      case MoodType.good: return 'Mirë';
      case MoodType.neutral: return 'Neutral';
      case MoodType.sad: return 'E mërzitur';
      case MoodType.anxious: return 'Në ankth';
      case MoodType.overwhelmed: return 'E mbingarkuar';
    }
  }

  Color _getColorForMood(MoodType mood) {
    switch (mood) {
      case MoodType.happy: return const Color(0xFF4CAF50);
      case MoodType.good: return const Color(0xFF81C784);
      case MoodType.neutral: return const Color(0xFFFFB74D);
      case MoodType.sad: return const Color(0xFF42A5F5);
      case MoodType.anxious: return const Color(0xFF7E57C2);
      case MoodType.overwhelmed: return const Color(0xFFE57373);
    }
  }
}
