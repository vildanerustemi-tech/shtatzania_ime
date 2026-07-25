import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Libri i Kujtimeve'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddBabyMemoryScreen()),
            ),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: Consumer<MemoryBookController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator(color: BabyTheme.primary));
          }

          if (controller.memories.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              _buildHeader(controller),
              Expanded(
                child: _buildTimeline(controller.memories, userId),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final book = await context.read<MemoryBookController>().generateBook(userId, 'sq');
          if (book != null && mounted) {
            // Show Interstitial Ad after completed action
            AdService().showInterstitialAd();
            
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => GenerateBookScreen(book: book)),
            );
          }
        },
        backgroundColor: BabyTheme.primary,
        icon: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
        label: const Text('KRIJO LIBRIN AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildHeader(MemoryBookController controller) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ditari i Bebit',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: BabyTheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${controller.memories.length} kujtime të ruajtura',
            style: const TextStyle(fontSize: 16, color: BabyTheme.textSecondary),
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
            const Icon(Icons.book_rounded, size: 80, color: Colors.grey),
            const SizedBox(height: 24),
            const Text(
              'Asnjë kujtim ende',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Filloni të dokumentoni rrugëtimin tuaj të mrekullueshëm nga shtatzënia deri te hapat e parë.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddBabyMemoryScreen()),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BabyTheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('SHTO KUJTIMIN E PARË', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(List<BabyMemory> memories, String userId) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: memories.length,
      itemBuilder: (context, index) {
        final memory = memories[index];
        return _buildTimelineItem(memory, userId);
      },
    );
  }

  Widget _buildTimelineItem(BabyMemory memory, String userId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: BabyTheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: BabyTheme.primary.withOpacity(0.2),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: PremiumCard(
                padding: EdgeInsets.zero,
                onTap: () => _showMemoryOptions(memory, userId),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (memory.mediaUrl != null)
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                        child: Image.network(
                          memory.mediaUrl!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  DateFormat('dd MMM yyyy', 'sq').format(memory.date),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: BabyTheme.primary,
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (memory.babyAge != null) ...[
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    memory.babyAge!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: BabyTheme.textSecondary.withOpacity(0.8),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.right,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            memory.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: BabyTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            memory.description,
                            style: const TextStyle(
                              fontSize: 14,
                              color: BabyTheme.textSecondary,
                              height: 1.4,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMemoryOptions(BabyMemory memory, String userId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassCard(
        borderRadius: 32,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.share_rounded, color: BabyTheme.primary),
              title: const Text('Shpërndaj kujtimin'),
              onTap: () {
                Navigator.pop(context);
                // Share logic
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
              title: const Text('Fshi kujtimin'),
              onTap: () {
                Navigator.pop(context);
                context.read<MemoryBookController>().deleteMemory(memory.id, userId);
              },
            ),
          ],
        ),
      ),
    );
  }
}
