import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/screens/ai/ai_assistant_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/forum_screen.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/features/ai_mood_tracker/presentation/screens/mood_tracker_screen.dart';
import 'package:shtatzania_ime_new/screens/daily_ai_coach_screen.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:shtatzania_ime_new/services/premium_feature_catalog.dart';
import 'package:shtatzania_ime_new/services/premium_service.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppTheme.textPrimary,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                l10n.toolsAndTracking,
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
              children: [const BannerAdWidget(), const SizedBox(height: 8)],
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
                  title: l10n.dailyAiCoach,
                  iconPath: 'assets/icon/3d/daily_ai_coach.png',
                  onTap: () => _openPremiumFeature(
                    context,
                    PremiumFeature.dailyCoach,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DailyAICoachScreen(week: 0),
                      ),
                    ),
                  ),
                ),
                _ToolCard(
                  title: l10n.aiKitchen,
                  iconPath: 'assets/icon/3d/ai_nutrition_coach.png',
                  onTap: () => _openPremiumFeature(
                    context,
                    PremiumFeature.nutritionCoach,
                    () => Navigator.pushNamed(context, '/ai-nutrition'),
                  ),
                ),
                _ToolCard(
                  title: l10n.shoppingAssistant,
                  iconPath: 'assets/icon/3d/ai_baby_shopping.png',
                  onTap: () => _openPremiumFeature(
                    context,
                    PremiumFeature.babyShopping,
                    () => Navigator.pushNamed(context, '/ai-shopping'),
                  ),
                ),
                _ToolCard(
                  title: l10n.aiBabyNames,
                  iconPath: 'assets/icon/3d/ai_name_generator.png',
                  onTap: () => _openPremiumFeature(
                    context,
                    PremiumFeature.babyNames,
                    () => Navigator.pushNamed(context, '/ai-baby-names'),
                  ),
                ),
                _ToolCard(
                  title: l10n.aiPregnancyScan,
                  iconPath: 'assets/icon/3d/ai_pregnancy_scan.png',
                  onTap: () => _openPremiumFeature(
                    context,
                    PremiumFeature.pregnancyScan,
                    () => Navigator.pushNamed(context, '/ai-scan'),
                  ),
                ),
                _ToolCard(
                  title: l10n.wellnessAI,
                  iconPath: 'assets/icon/3d/ai_mood_tracker.png',
                  onTap: () => _openPremiumFeature(
                    context,
                    PremiumFeature.moodTracker,
                    () => Navigator.pushNamed(context, '/ai-mood-tracker'),
                  ),
                ),
                _ToolCard(
                  title: l10n.hospitalBag,
                  iconPath: 'assets/icon/3d/ai_hospital_bag.png',
                  onTap: () => _openPremiumFeature(
                    context,
                    PremiumFeature.hospitalBag,
                    () => Navigator.pushNamed(context, '/hospital-bag'),
                  ),
                ),
                _ToolCard(
                  title: l10n.aiJourney,
                  iconPath: 'assets/icon/3d/pregnancy_journey_replay.png',
                  onTap: () => _openPremiumFeature(
                    context,
                    PremiumFeature.pregnancyJourney,
                    () => Navigator.pushNamed(context, '/journey-replay'),
                  ),
                ),
                _ToolCard(
                  title: l10n.memoryBook,
                  iconPath: 'assets/icon/3d/ai_baby_memory.png',
                  onTap: () => _openPremiumFeature(
                    context,
                    PremiumFeature.memoryBook,
                    () => Navigator.pushNamed(context, '/baby-memory-book'),
                  ),
                ),
                _ToolCard(
                  title: l10n.baby,
                  iconPath: 'assets/icon/3d/baby.png',
                  onTap: () => Navigator.pushNamed(context, '/baby'),
                ),
                _ToolCard(
                  title: l10n.music,
                  iconPath: 'assets/icon/3d/music.png',
                  onTap: () => Navigator.pushNamed(context, '/music'),
                ),
                _ToolCard(
                  title: l10n.vitamins,
                  iconPath: 'assets/icon/3d/vitamins.png',
                  onTap: () => Navigator.pushNamed(context, '/vitamins'),
                ),
                _ToolCard(
                  title: l10n.exercises,
                  iconPath: 'assets/icon/3d/exercise.png',
                  onTap: () => Navigator.pushNamed(context, '/exercises'),
                ),
                _ToolCard(
                  title: l10n.checklist,
                  iconPath: 'assets/icon/3d/checklist.png',
                  onTap: () => Navigator.pushNamed(context, '/checklist'),
                ),
                _ToolCard(
                  title: l10n.food,
                  iconPath: 'assets/icon/3d/food.png',
                  onTap: () => Navigator.pushNamed(context, '/nutrition'),
                ),
                _ToolCard(
                  title: l10n.symptoms,
                  iconPath: 'assets/icon/3d/symptoms.png',
                  onTap: () => Navigator.pushNamed(context, '/symptoms'),
                ),
                _ToolCard(
                  title: l10n.checkups,
                  iconPath: 'assets/icon/3d/checkups.png',
                  onTap: () => Navigator.pushNamed(context, '/checkups'),
                ),
                _ToolCard(
                  title: l10n.reminders,
                  iconPath: 'assets/icon/3d/reminder.png',
                  onTap: () => Navigator.pushNamed(context, '/reminders'),
                ),
                _ToolCard(
                  title: l10n.kicks,
                  iconPath: 'assets/icon/3d/kick_counter.png',
                  onTap: () => Navigator.pushNamed(context, '/kick-counter'),
                ),
                _ToolCard(
                  title: l10n.glucose,
                  iconPath: 'assets/icon/3d/glucose.png',
                  onTap: () => Navigator.pushNamed(context, '/glucose'),
                ),
                _ToolCard(
                  title: l10n.weight,
                  iconPath: 'assets/icon/3d/weight.png',
                  onTap: () => Navigator.pushNamed(context, '/weight'),
                ),
                _ToolCard(
                  title: l10n.ovulation,
                  iconPath: 'assets/icon/3d/ovulation.png',
                  onTap: () => Navigator.pushNamed(context, '/ovulation'),
                ),
                _ToolCard(
                  title: l10n.calculator,
                  iconPath: 'assets/icon/3d/calculator_pregnancy.png',
                  onTap: () => Navigator.pushNamed(context, '/calculator'),
                ),
                _ToolCard(
                  title: l10n.askAi,
                  iconPath: 'assets/icon/3d/ai_assistant.png',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AIAssistantScreen(),
                    ),
                  ),
                ),
                _ToolCard(
                  title: l10n.forum,
                  iconPath: 'assets/icon/3d/forum.png',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ForumScreen()),
                  ),
                ),
                _ToolCard(
                  title: l10n.bloodPressure,
                  iconPath: 'assets/icon/3d/blood_pressure.png',
                  onTap: () => Navigator.pushNamed(context, '/bp'),
                ),
                _ToolCard(
                  title: l10n.photos,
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

  Future<void> _openPremiumFeature(
    BuildContext context,
    PremiumFeature feature,
    VoidCallback openFeature,
  ) async {
    final languageCode = Localizations.localeOf(context).languageCode;

    if (!PremiumFeatureCatalog.requiresPremiumInLanguage(
      feature,
      languageCode,
    )) {
      openFeature();
      return;
    }

    try {
      final isPremium = await PremiumService().watchPremiumStatus().first;

      if (!context.mounted) return;

      if (isPremium) {
        openFeature();
      } else {
        Navigator.pushNamed(context, '/premium');
      }
    } catch (_) {
      if (!context.mounted) return;
      Navigator.pushNamed(context, '/premium');
    }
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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4A3A3A).withOpacity(0.05),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            children: [
              Positioned(
                top: -20,
                right: -20,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.03),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Image.asset(
                          iconPath,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.grid_view_rounded,
                                size: 40,
                                color: AppTheme.primaryColor,
                              ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.2,
                        height: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
