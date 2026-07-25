import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mirëqenia AI'),
        actions: [
          IconButton(
            onPressed: () {
              // Reminders or settings
            },
            icon: const Icon(Icons.notifications_active_outlined),
          ),
        ],
      ),
      body: Consumer<MoodController>(
        builder: (context, controller, child) {
          if (controller.entries.isEmpty) {
            return _buildEmptyState();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCurrentMoodHeader(controller),
                const SizedBox(height: 32),
                const SectionHeader(title: 'Ecuria Emocionale'),
                const SizedBox(height: 16),
                MoodChartWidget(entries: controller.entries),
                const SizedBox(height: 32),
                const SectionHeader(title: 'Mbështetja AI & Ditari'),
                const SizedBox(height: 16),
                ...controller.entries.take(5).map((entry) => _buildAIJournalCard(entry)),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MoodCheckInScreen(pregnancyWeek: 24)), // Should get week from state
          );
          if (result == true) {
            AdService().showInterstitialAd();
          }
        },
        backgroundColor: BabyTheme.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('SI NDIHENI SOT?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_outline_rounded, size: 80, color: Colors.grey),
            const SizedBox(height: 24),
            const Text(
              'Rrugëtimi juaj emocional',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Gjurmoni disponimin tuaj çdo ditë për të marrë mbështetje të personalizuar nga AI.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MoodCheckInScreen(pregnancyWeek: 24)),
              ),
              style: ElevatedButton.styleFrom(backgroundColor: BabyTheme.primary),
              child: const Text('FILLONI CHECK-IN', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentMoodHeader(MoodController controller) {
    final lastEntry = controller.entries.first;
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Text(_getEmojiForMood(lastEntry.mood), style: const TextStyle(fontSize: 48)),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Sot ndiheni', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                Text(
                  _getMoodName(lastEntry.mood),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: BabyTheme.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Regjistruar më ${DateFormat('HH:mm').format(lastEntry.createdAt)}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIJournalCard(MoodEntry entry) {
    if (entry.notes.isEmpty && entry.aiResponse == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(_getEmojiForMood(entry.mood), style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  DateFormat('dd MMM yyyy').format(entry.createdAt),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
            if (entry.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                entry.notes,
                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
              ),
            ],
            if (entry.aiResponse != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: BabyTheme.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: BabyTheme.primary.withOpacity(0.1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: BabyTheme.primary, size: 16),
                        SizedBox(width: 8),
                        Text('Mbështetja AI', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: BabyTheme.primary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.aiResponse!,
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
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
      case MoodType.sad: return 'E mrzitur';
      case MoodType.anxious: return 'Në ankth';
      case MoodType.overwhelmed: return 'E mbingarkuar';
    }
  }
}
