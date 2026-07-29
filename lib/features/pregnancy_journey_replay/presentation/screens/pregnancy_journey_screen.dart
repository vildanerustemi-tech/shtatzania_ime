import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/journey_controller.dart';
import 'add_memory_screen.dart';
import 'ai_story_replay_screen.dart';
import '../widgets/journey_timeline_widget.dart';

class PregnancyJourneyScreen extends StatefulWidget {
  const PregnancyJourneyScreen({super.key});

  @override
  State<PregnancyJourneyScreen> createState() => _PregnancyJourneyScreenState();
}

class _PregnancyJourneyScreenState extends State<PregnancyJourneyScreen> {
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<JourneyController>().loadJourney(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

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
        body: Consumer<JourneyController>(
          builder: (context, controller, child) {
            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildWelcomeHeader(),
                      const SizedBox(height: 24),
                      _buildJourneyOverview(controller),
                      const SizedBox(height: 32),
                      _buildAIGenCard(userId, controller),
                      const SizedBox(height: 40),
                      _buildSectionLabel('LINJA E KOHËS'),
                      const SizedBox(height: 20),
                    ]),
                  ),
                ),
                if (controller.memories.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: JourneyTimelineWidget(memories: controller.memories),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            );
          },
        ),
        floatingActionButton: _buildFAB(),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      backgroundColor: kBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: const Text(
        'Rrugëtimi im',
        style: TextStyle(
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
            MaterialPageRoute(builder: (context) => const AddMemoryScreen()),
          ),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kPrimary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add_a_photo_rounded, color: kPrimary, size: 22),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kujtimet e çmuara',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 4),
        Text(
          'Dokumentoni çdo moment të këtij rrugëtimi.',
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

  Widget _buildJourneyOverview(JourneyController controller) {
    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            '${controller.memories.length}',
            'Kujtime',
            Icons.favorite_rounded,
            kPrimary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatItem(
            'Java ${controller.memories.isEmpty ? 0 : controller.memories.map((e) => e.pregnancyWeek).reduce((a, b) => a > b ? a : b)}',
            'Statusi',
            Icons.auto_graph_rounded,
            const Color(0xFF42A5F5),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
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
    );
  }

  Widget _buildAIGenCard(String userId, JourneyController controller) {
    final bool isLoading = controller.isBusy;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kPrimary, Color(0xFFFF85B3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 25, offset: const Offset(0, 12)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading
              ? null
              : () async {
                  final replay = await controller.createReplay(
                    userId: userId,
                    language: 'sq',
                  );

                  if (controller.error != null && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(controller.error!),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }

                  if (replay != null && mounted) {
                    AdService().showInterstitialAd();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AIStoryReplayScreen(replay: replay),
                      ),
                    );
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
                          isLoading ? 'DUKE PËRPUNUAR' : 'AI REPLAY',
                          style: const TextStyle(color: kWhite, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isLoading ? 'Duke u gjeneruar...' : 'Përmbledhja AI',
                        style: const TextStyle(color: kWhite, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isLoading
                            ? 'AI po shndërron kujtimet tuaja në një histori të mrekullueshme. Ju lutem prisni...'
                            : 'AI do të shndërrojë rrugëtimin tuaj në një histori vizuale.',
                        style: TextStyle(color: kWhite.withOpacity(0.9), fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(color: kWhite, shape: BoxShape.circle),
                  child: isLoading
                      ? const SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(
                            color: kPrimary,
                            strokeWidth: 3,
                          ),
                        )
                      : const Icon(Icons.auto_awesome_rounded, color: kPrimary, size: 32),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AddMemoryScreen()),
      ),
      backgroundColor: kPrimary,
      elevation: 10,
      icon: const Icon(Icons.add_a_photo_rounded, color: kWhite, size: 24),
      label: const Text('SHTO KUJTIM', style: TextStyle(color: kWhite, fontWeight: FontWeight.w900, letterSpacing: 1)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: kWhite,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.05), blurRadius: 20)],
              ),
              child: const Icon(Icons.auto_stories_rounded, size: 80, color: Color(0xFFF8DCE8)),
            ),
            const SizedBox(height: 40),
            const Text(
              'Filloni ditarin tuaj',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            Text(
              'Shtoni foton e parë ose një shënim për të nisur rrugëtimin tuaj vizual.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextGrey, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 64,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddMemoryScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimary,
                  foregroundColor: kWhite,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  elevation: 8,
                ),
                child: const Text('SHTO KUJTIMIN E PARË', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
