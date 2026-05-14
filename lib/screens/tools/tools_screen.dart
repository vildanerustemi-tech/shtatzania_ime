import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/screens/ai/ai_assistant_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/forum_screen.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 100.0,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.backgroundColor,
            surfaceTintColor: AppTheme.backgroundColor,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Të gjitha mjetet',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                const BannerAdWidget(),
                const SizedBox(height: 8),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.85,
              children: [
                _ToolCard(
                  title: 'Bebi',
                  iconPath: 'assets/icon/3d/baby.png',
                  onTap: () => Navigator.pushNamed(context, '/baby'),
                ),
                _ToolCard(
                  title: 'Muzikë',
                  iconPath: 'assets/icon/3d/music.png',
                  onTap: () => Navigator.pushNamed(context, '/music'),
                ),
                _ToolCard(
                  title: 'Vitaminat',
                  iconPath: 'assets/icon/3d/vitamins.png',
                  onTap: () => Navigator.pushNamed(context, '/vitamins'),
                ),
                _ToolCard(
                  title: 'Ushtrime',
                  iconPath: 'assets/icon/3d/exercise.png',
                  onTap: () => Navigator.pushNamed(context, '/exercises'),
                ),
                _ToolCard(
                  title: 'Checklist',
                  iconPath: 'assets/icon/3d/checklist.png',
                  onTap: () => Navigator.pushNamed(context, '/checklist'),
                ),
                _ToolCard(
                  title: 'Ushqimi',
                  iconPath: 'assets/icon/3d/food.png',
                  onTap: () => Navigator.pushNamed(context, '/nutrition'),
                ),
                _ToolCard(
                  title: 'Simptomat',
                  iconPath: 'assets/icon/3d/symptoms.png',
                  onTap: () => Navigator.pushNamed(context, '/symptoms'),
                ),
                _ToolCard(
                  title: 'Kontrollat',
                  iconPath: 'assets/icon/3d/checkups.png',
                  onTap: () => Navigator.pushNamed(context, '/checkups'),
                ),
                _ToolCard(
                  title: 'Emra Bebe',
                  iconPath: 'assets/icon/3d/baby_names.png',
                  onTap: () => Navigator.pushNamed(context, '/baby-names'),
                ),
                _ToolCard(
                  title: 'Kujtesat',
                  iconPath: 'assets/icon/3d/reminder.png',
                  onTap: () => Navigator.pushNamed(context, '/reminders'),
                ),
                _ToolCard(
                  title: 'Shkelmimet',
                  iconPath: 'assets/icon/3d/kick_counter.png',
                  onTap: () => Navigator.pushNamed(context, '/kick-counter'),
                ),
                _ToolCard(
                  title: 'Glukoza',
                  iconPath: 'assets/icon/3d/glucose.png',
                  onTap: () => Navigator.pushNamed(context, '/glucose'),
                ),
                _ToolCard(
                  title: 'Pesha',
                  iconPath: 'assets/icon/3d/weight.png',
                  onTap: () => Navigator.pushNamed(context, '/weight'),
                ),
                _ToolCard(
                  title: 'Ovulimi',
                  iconPath: 'assets/icon/3d/ovulation.png',
                  onTap: () => Navigator.pushNamed(context, '/ovulation'),
                ),
                _ToolCard(
                  title: 'Kalkulator',
                  iconPath: 'assets/icon/3d/calculator_pregnancy.png',
                  onTap: () => Navigator.pushNamed(context, '/calculator'),
                ),
                _ToolCard(
                  title: 'Pyet AI',
                  iconPath: 'assets/icon/3d/ai_assistant.png',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AIAssistantScreen())),
                ),
                _ToolCard(
                  title: 'Forumi',
                  iconPath: 'assets/icon/3d/forum.png',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForumScreen())),
                ),
                _ToolCard(
                  title: 'Tensioni',
                  iconPath: 'assets/icon/3d/blood_pressure.png',
                  onTap: () => Navigator.pushNamed(context, '/bp'),
                ),
                _ToolCard(
                  title: 'Fotot',
                  iconPath: 'assets/icon/3d/camera.png',
                  onTap: () => Navigator.pushNamed(context, '/photos'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final String title;
  final String iconPath;
  final VoidCallback onTap;

  const _ToolCard({
    required this.title,
    required this.iconPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: AppTheme.softCardDecoration,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Image.asset(
                  iconPath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.grid_view_rounded,
                    size: 40,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20.0, left: 8, right: 8),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
