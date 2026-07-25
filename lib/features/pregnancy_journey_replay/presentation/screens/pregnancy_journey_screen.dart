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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rrugëtimi i Shtatzënisë'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddMemoryScreen()),
            ),
            icon: const Icon(Icons.add_a_photo_rounded),
            tooltip: 'Shto Kujtim',
          ),
        ],
      ),
      body: Consumer<JourneyController>(
        builder: (context, controller, child) {
          return Column(
            children: [
              _buildHeader(controller, userId),
              Expanded(
                child: controller.memories.isEmpty
                    ? _buildEmptyState()
                    : JourneyTimelineWidget(memories: controller.memories),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final replay = await context.read<JourneyController>().createReplay(
                userId: userId,
                language: 'sq',
              );
          if (replay != null && mounted) {
            // Show Interstitial Ad after completed action
            AdService().showInterstitialAd();

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AIStoryReplayScreen(replay: replay),
              ),
            );
          }
        },
        backgroundColor: BabyTheme.primary,
        icon: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
        label: const Text('Gjenero Replay me AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildHeader(JourneyController controller, String userId) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kujtimet Tuaja',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: BabyTheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Çdo moment bëhet një kujtim i paharrueshëm.',
            style: TextStyle(fontSize: 16, color: BabyTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_stories_rounded, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 24),
            const Text(
              'Filloni ditarin tuaj',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Shtoni foton e parë ose një shënim për të nisur rrugëtimi tuaj vizual.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddMemoryScreen()),
              ),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('SHTO KUJTIMIN E PARË', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: BabyTheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
