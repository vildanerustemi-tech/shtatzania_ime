import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/hospital_bag_item.dart';
import '../controllers/hospital_bag_controller.dart';
import 'hospital_bag_onboarding_screen.dart';

class HospitalBagMainScreen extends StatefulWidget {
  const HospitalBagMainScreen({super.key});

  @override
  State<HospitalBagMainScreen> createState() => _HospitalBagMainScreenState();
}

class _HospitalBagMainScreenState extends State<HospitalBagMainScreen> {
  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<HospitalBagController>().loadChecklist(userId);
    }
  }

  void _shareChecklist(HospitalBagChecklist checklist) {
    String text = 'Lista ime e çantës së spitalit (Përgatitja: ${(checklist.progress * 100).toInt()}%)\n\n';
    for (var cat in checklist.categories) {
      text += '📍 ${cat.title}\n';
      for (var item in cat.items) {
        text += '${item.isCompleted ? "✅" : "⬜"} ${item.name}\n';
      }
      text += '\n';
    }
    text += 'Gjetur me ndihmën e AI në aplikacionin "Shtatzania Ime".';
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Çanta e Spitalit'),
        actions: [
          Consumer<HospitalBagController>(
            builder: (context, controller, child) {
              if (controller.checklist == null) return const SizedBox.shrink();
              return IconButton(
                onPressed: () => _shareChecklist(controller.checklist!),
                icon: const Icon(Icons.share_rounded),
              );
            },
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HospitalBagOnboardingScreen()),
              );
            },
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Rifillo listën',
          ),
        ],
      ),
      body: Consumer<HospitalBagController>(
        builder: (context, controller, child) {
          final checklist = controller.checklist;

          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (checklist == null) {
            return _buildEmptyState();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProgressCard(checklist),
                const SizedBox(height: 24),
                ...checklist.categories.map((cat) => _buildCategorySection(cat)),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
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
            const Icon(Icons.shopping_bag_rounded, size: 80, color: Colors.grey),
            const SizedBox(height: 24),
            const Text(
              'Nuk keni asnjë listë ende',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Lejoni AI tju ndihmojë të përgatitni çantën tuaj të spitalit.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HospitalBagOnboardingScreen()),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: BabyTheme.primary),
              child: const Text('KRIJO LISTËN ME AI', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(HospitalBagChecklist checklist) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: checklist.progress,
                  strokeWidth: 8,
                  backgroundColor: BabyTheme.primary.withOpacity(0.1),
                  color: BabyTheme.primary,
                ),
                Text(
                  '${(checklist.progress * 100).toInt()}%',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Çanta është gati?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 4),
                Text(
                  'Përfundo listën për të qenë e sigurt para lindjes.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(HospitalBagCategory category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
          child: Text(
            category.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: BabyTheme.textPrimary),
          ),
        ),
        ...category.items.map((item) => _buildChecklistItem(category.title, item)),
      ],
    );
  }

  Widget _buildChecklistItem(String categoryTitle, HospitalBagItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: PremiumCard(
        onTap: () => context.read<HospitalBagController>().toggleItem(categoryTitle, item.name),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Checkbox(
              value: item.isCompleted,
              activeColor: BabyTheme.primary,
              onChanged: (val) => context.read<HospitalBagController>().toggleItem(categoryTitle, item.name),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                      color: item.isCompleted ? Colors.grey : Colors.black87,
                    ),
                  ),
                  if (item.description.isNotEmpty)
                    Text(
                      item.description,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                ],
              ),
            ),
            if (item.priority == 'high')
              const Icon(Icons.priority_high_rounded, color: Colors.redAccent, size: 16),
          ],
        ),
      ),
    );
  }
}
