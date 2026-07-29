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

  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kGold = Color(0xFFD4AF37);
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);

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
      builder: (context) => const Center(child: CircularProgressIndicator(color: kPrimary)),
    );

    try {
      final Uint8List? imageBytes = await _screenshotController.captureFromWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1080, 1920)),
          child: Material(
            type: MaterialType.transparency,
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
                SnackBar(
                  content: const Text('Arritja u ruajt me sukses në galeri! ✨'),
                  backgroundColor: const Color(0xFF4CAF50),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              );
            }
          } catch (e) {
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
      if (mounted) {
        if (Navigator.canPop(context)) Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gabim: ${e.toString()}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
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
                backgroundColor: kBackground,
                body: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    _buildSliverAppBar(),
                    StreamBuilder<List<MilestoneEntry>>(
                      stream: _service.getMilestones(),
                      builder: (context, snapshot) {
                        final milestones = snapshot.data ?? [];
                        
                        return SliverPadding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final data = _milestonesData[index];
                                final entry = milestones.firstWhere((m) => m.title == data['title'], 
                                  orElse: () => MilestoneEntry(id: '', title: data['title'], category: data['cat']));
                                return _buildMilestoneCard(data, entry, babyName, index);
                              },
                              childCount: _milestonesData.length,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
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
              colors: const [kPrimary, Color(0xFF42A5F5), Colors.purple, kGold],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 180.0,
      floating: false,
      pinned: true,
      backgroundColor: kBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: kWhite,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: const Text(
          'Timeline i Arritjeve',
          style: TextStyle(
            color: kTextDark,
            fontWeight: FontWeight.w900,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 60, bottom: 20),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [kPrimary.withOpacity(0.1), kBackground],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -30,
                top: 20,
                child: Opacity(
                  opacity: 0.1,
                  child: Icon(Icons.auto_awesome_rounded, size: 180, color: kPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMilestoneCard(Map<String, dynamic> data, MilestoneEntry entry, String babyName, int index) {
    final bool isCompleted = entry.isCompleted;
    
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index * 100)),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: child,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showDetailSheet(data, entry, babyName),
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: isCompleted ? kPrimary.withOpacity(0.1) : kBackground,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isCompleted ? Icons.stars_rounded : Icons.radio_button_unchecked_rounded,
                          color: isCompleted ? kPrimary : kTextGrey.withOpacity(0.3),
                          size: 32,
                        ),
                      ),
                      if (isCompleted)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle),
                            child: const Icon(Icons.check, color: Colors.white, size: 10),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['title'],
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: isCompleted ? kTextDark : kTextDark.withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (isCompleted && entry.date != null)
                          Text(
                            DateFormat('dd MMM yyyy', 'sq').format(entry.date!),
                            style: const TextStyle(color: kPrimary, fontSize: 12, fontWeight: FontWeight.w800),
                          )
                        else
                          Text(
                            'Rreth muajit ${data['age']}',
                            style: TextStyle(color: kTextGrey.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: kTextGrey.withOpacity(0.3), size: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDetailSheet(Map<String, dynamic> data, MilestoneEntry entry, String babyName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
        ),
        padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).padding.bottom + 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: kTextGrey.withOpacity(0.2), borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 32),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: kBackground,
                borderRadius: BorderRadius.circular(32),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Image.asset(getMilestoneImage(data['title']), fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 32),
            if (entry.isCompleted)
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: kGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: kGold.withOpacity(0.2)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.workspace_premium_rounded, color: kGold, size: 18),
                    SizedBox(width: 8),
                    Text("MOMENT I ARRRITUR", style: TextStyle(color: kGold, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)),
                  ],
                ),
              ),
            Text(data['title'], style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5)),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(data['tip'], textAlign: TextAlign.center, style: TextStyle(color: kTextGrey, height: 1.6, fontSize: 15, fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 40),
            
            if (entry.isCompleted) ...[
              _buildActionButton(
                onTap: () {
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
                icon: Icons.auto_awesome_rounded,
                label: 'KRIJO STORY PREMIUM ✨',
                isPrimary: true,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      onTap: () => _handleImageAction(babyName, entry.title, entry.date ?? DateTime.now(), entry.category, false),
                      icon: Icons.share_rounded,
                      label: 'SHPËRNDAJE',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionButton(
                      onTap: () => _handleImageAction(babyName, entry.title, entry.date ?? DateTime.now(), entry.category, true),
                      icon: Icons.save_alt_rounded,
                      label: 'RUAJ',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
            
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: kBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              child: SwitchListTile.adaptive(
                title: const Text('Shëno si të arritur', style: TextStyle(fontWeight: FontWeight.w900, color: kTextDark)),
                value: entry.isCompleted,
                activeColor: kPrimary,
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
                    Navigator.pop(context);
                    Future.delayed(const Duration(milliseconds: 300), () {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Urime! Arritja u ruajt me sukses! 🎉'),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          backgroundColor: const Color(0xFF4CAF50),
                          action: SnackBarAction(
                            label: 'LIBRIN E KUJTIMEVE',
                            textColor: Colors.white,
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const AddBabyMemoryScreen()));
                            },
                          ),
                        ),
                      );
                    });
                  } else {
                    Navigator.pop(context);
                  }
                  _adService.showInterstitialAd();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({required VoidCallback onTap, required IconData icon, required String label, bool isPrimary = false}) {
    return Container(
      height: 60,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: isPrimary ? [BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))] : [],
      ),
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: isPrimary ? Colors.white : kPrimary, size: 20),
        label: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 14,
            color: isPrimary ? Colors.white : kPrimary,
            letterSpacing: 0.5,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? kPrimary : kWhite,
          foregroundColor: isPrimary ? kWhite : kPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: isPrimary ? BorderSide.none : const BorderSide(color: kPrimary, width: 1.5),
          ),
        ),
      ),
    );
  }
}
