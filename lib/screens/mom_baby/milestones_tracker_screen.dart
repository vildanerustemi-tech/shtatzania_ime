import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import 'package:confetti/confetti.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/shareable_milestone_card.dart';
import 'story_generator_screen.dart';
import 'package:shtatzania_ime_new/features/baby_memory_book/presentation/screens/add_baby_memory_screen.dart';

class MilestonesTrackerScreen extends StatefulWidget {
  const MilestonesTrackerScreen({super.key});

  @override
  State<MilestonesTrackerScreen> createState() => _MilestonesTrackerScreenState();
}

class _MilestonesTrackerScreenState extends State<MilestonesTrackerScreen> {
  final BabyTrackerService _service = BabyTrackerService();
  final AdService _adService = AdService();
  final ScreenshotController _screenshotController = ScreenshotController();
  late ConfettiController _confettiController;

  final List<Map<String, dynamic>> _milestonesData = [
    {'title': 'Buzëqeshja e parë', 'cat': 'social', 'age': 2, 'tip': 'Buzëqeshja sociale zakonisht fillon rreth muajit të dytë.'},
    {'title': 'Kontrolli i kokës', 'cat': 'motor', 'age': 3, 'tip': 'Në bark, bebi ngre kokën dhe gjoksin.'},
    {'title': 'Rrotullimi', 'cat': 'motor', 'age': 5, 'tip': 'Mund të rrotullohet nga barku në shpinë.'},
    {'title': 'Qëndrimi ulur', 'cat': 'motor', 'age': 7, 'tip': 'Qëndron ulur pa ndihmë për periudha të shkurtra.'},
    {'title': 'Zvarritja', 'cat': 'motor', 'age': 9, 'tip': 'Fillon të lëvizë nëpër dhomë me katër këmbë.'},
    {'title': 'Pinceta (kapja)', 'cat': 'motor', 'age': 10, 'tip': 'Përdor gishtin e madh dhe tregues për të kapur objekte.'},
    {'title': 'Ecja me ndihmë', 'cat': 'motor', 'age': 11, 'tip': 'Ngrihet në këmbë duke u mbajtur pas mobiljeve.'},
    {'title': 'Fjalët e para', 'cat': 'language', 'age': 12, 'tip': 'Thotë "Mami" ose "Babi" me kuptim.'},
    {'title': 'Hapat e parë', 'cat': 'motor', 'age': 13, 'tip': 'Ecën disa hapa pa ndihmë.'},
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  String getMilestoneImage(String title) {
    switch (title) {
      case 'Buzëqeshja e parë':
        return 'assets/milestones/milestone_first_smile.png';
      case 'Kontrolli i kokës':
        return 'assets/milestones/milestone_head_control.png';
      case 'Rrotullimi':
        return 'assets/milestones/milestone_rolling_over.png';
      case 'Qëndrimi ulur':
        return 'assets/milestones/milestone_sitting.png';
      case 'Zvarritja':
        return 'assets/milestones/milestone_crawling.png';
      case 'Pinceta (kapja)':
        return 'assets/milestones/milestone_pincher_grasp.png';
      case 'Ecja me ndihmë':
        return 'assets/milestones/milestone_walking_support.png';
      case 'Fjalët e para':
        return 'assets/milestones/milestone_first_words.png';
      case 'Hapat e parë':
        return 'assets/milestones/milestone_first_steps.png';
      default:
        return 'assets/milestones/milestone_first_smile.png';
    }
  }

  Future<void> _handleImageAction(String babyName, String title, DateTime date, String category, bool isSaveOnly) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final Uint8List? imageBytes = await _screenshotController.captureFromWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1080, 1920)),
          child: Material(
            child: ShareableMilestoneCard(
              babyName: babyName,
              milestoneTitle: title,
              date: date,
              category: category,
            ),
          ),
        ),
      );

      if (mounted) Navigator.pop(context);

      if (imageBytes != null) {
        final directory = await getTemporaryDirectory();
        final path = '${directory.path}/milestone_${DateTime.now().millisecondsSinceEpoch}.png';
        final imageFile = File(path);
        await imageFile.writeAsBytes(imageBytes);

        if (isSaveOnly) {
          try {
            await Gal.putImage(path);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Arritja u ruajt me sukses në galeri!')),
              );
            }
          } catch (e) {
            debugPrint("SAVE ERROR (iOS/Android): $e");
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Dështoi ruajtja: Ju lutem kontrolloni lejet e galerisë.')),
              );
            }
          }
        } else {
          final box = context.findRenderObject() as RenderBox?;
          await Share.shareXFiles(
            [XFile(path)], 
            text: 'Shikoni arritjen e re të $babyName! 🎉 #ShtatzaniaIme',
            sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
          );
        }
      }
    } catch (e) {
      debugPrint("ACTION ERROR: $e");
      if (mounted) {
        if (Navigator.canPop(context)) Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gabim: ${e.toString()}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Stack(
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).snapshots(),
            builder: (context, userSnapshot) {
              String babyName = 'Bebi';
              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                final data = userSnapshot.data!.data() as Map<String, dynamic>?;
                if (data != null) {
                  babyName = data['babyName'] ?? data['fullName'] ?? 'Bebi';
                }
              }

              return Scaffold(
                appBar: AppBar(title: const Text('Arritjet e Bebes')),
                body: StreamBuilder<List<MilestoneEntry>>(
                  stream: _service.getMilestones(),
                  builder: (context, snapshot) {
                    final milestones = snapshot.data ?? [];
                    return ListView.builder(
                      padding: const EdgeInsets.all(24),
                      itemCount: _milestonesData.length,
                      itemBuilder: (context, index) {
                        final data = _milestonesData[index];
                        final entry = milestones.firstWhere((m) => m.title == data['title'], 
                          orElse: () => MilestoneEntry(id: '', title: data['title'], category: data['cat']));
                        return _buildMilestoneRow(data, entry, babyName);
                      },
                    );
                  },
                ),
              );
            },
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.pink, Colors.blue, Colors.purple, Colors.yellow],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneRow(Map<String, dynamic> data, MilestoneEntry entry, String babyName) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PremiumCard(
        onTap: () => _showDetailSheet(data, entry, babyName),
        child: Row(
          children: [
            Icon(entry.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, 
              color: entry.isCompleted ? BabyTheme.success : Colors.grey.shade300,
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['title'], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  if (entry.isCompleted && entry.date != null)
                    Text(
                      DateFormat('dd MMMM yyyy', 'sq').format(entry.date!),
                      style: TextStyle(color: BabyTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _showDetailSheet(Map<String, dynamic> data, MilestoneEntry entry, String babyName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 500),
        tween: Tween(begin: 0.0, end: 1.0),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return Transform.scale(
            scale: (0.8 + (0.2 * value)).clamp(0.0, 2.0),
            child: Opacity(
              opacity: value.clamp(0.0, 1.0),
              child: child,
            ),
          );
        },
        child: GlassCard(
          borderRadius: 32,
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 32, left: 24, right: 24, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              Image.asset(
                getMilestoneImage(data['title']),
                height: 220,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              if (entry.isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: BabyTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.emoji_events_rounded, color: Colors.orange, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        "🏆 ARRITJE E ZBULLUAR",
                        style: TextStyle(
                          color: BabyTheme.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Text(data['title'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Text(data['tip'], textAlign: TextAlign.center, style: TextStyle(color: BabyTheme.textSecondary, height: 1.5, fontSize: 15)),
              const SizedBox(height: 32),
              if (entry.isCompleted) ...[
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => StoryGeneratorScreen(
                          title: entry.title,
                          category: entry.category,
                          babyName: babyName,
                          date: entry.date ?? DateTime.now(),
                          existingAiStory: entry.aiStory,
                          onStoryGenerated: (story) {
                            _service.updateMilestone(MilestoneEntry(
                              id: entry.id,
                              title: entry.title,
                              category: entry.category,
                              isCompleted: entry.isCompleted,
                              date: entry.date,
                              notes: entry.notes,
                              aiStory: story,
                            ));
                          },
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                  label: const Text('KRIJO STORY PREMIUM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BabyTheme.primary,
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AddBabyMemoryScreen()),
                    );
                  },
                  icon: const Icon(Icons.book_rounded, color: BabyTheme.primary),
                  label: const Text('SHTO NË LIBRIN E KUJTIMEVE', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _handleImageAction(babyName, entry.title, entry.date ?? DateTime.now(), entry.category, false),
                        icon: const Icon(Icons.share_rounded),
                        label: const Text('SHPËRNDAJE'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _handleImageAction(babyName, entry.title, entry.date ?? DateTime.now(), entry.category, true),
                        icon: const Icon(Icons.save_alt_rounded),
                        label: const Text('RUAJ'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              SwitchListTile.adaptive(
                title: const Text('Shëno si të arritur', style: TextStyle(fontWeight: FontWeight.w800)),
                value: entry.isCompleted,
                activeColor: BabyTheme.primary,
                onChanged: (val) {
                  final updated = MilestoneEntry(
                    id: entry.id,
                    title: entry.title,
                    category: entry.category,
                    isCompleted: val,
                    date: val ? DateTime.now() : null,
                    aiStory: entry.aiStory,
                  );
                  
                  if (entry.id.isEmpty) {
                    _service.addMilestone(updated);
                  } else {
                    _service.updateMilestone(updated);
                  }
                  
                  if (val) {
                    _confettiController.play();
                    // Close the sheet before showing SnackBar
                    Navigator.pop(context);
                    
                    // Delay SnackBar slightly to ensure sheet is gone
                    Future.delayed(const Duration(milliseconds: 300), () {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Urime! Dëshironi ta ruani këtë arritje në Librin e Kujtimeve?'),
                          action: SnackBarAction(
                            label: 'PO',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const AddBabyMemoryScreen()),
                              );
                            },
                          ),
                        ),
                      );
                    });
                  } else {
                    Navigator.pop(context);
                  }
                  
                  _adService.showInterstitial();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
