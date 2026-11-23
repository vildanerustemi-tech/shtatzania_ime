import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:shtatzania_ime_new/utils/baby_utils.dart';

class MomBabyScreen extends StatelessWidget {
  const MomBabyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final babyService = BabyTrackerService();
    final l10n = AppLocalizations.of(context)!;

    return Theme(
      data: BabyTheme.theme,
      child: StreamBuilder<DocumentSnapshot?>(
        stream: babyService.watchUserDoc(),
        builder: (context, snapshot) {
          final userData = snapshot.data?.data() as Map<String, dynamic>?;
          final modeIndex = userData?['appMode'] as int? ?? 0;
          final mode = modeIndex == 1 ? AppMode.baby : AppMode.pregnancy;
          final isBabyMode = mode == AppMode.baby;

          final String babyName =
              userData?['babyName'] ??
              userData?['fullName'] ??
              l10n.settingsBabyDefault;
          final Timestamp? birthTimestamp =
              userData?['birthDate'] as Timestamp?;
          final DateTime? birthDate = birthTimestamp?.toDate();

          return Scaffold(
            backgroundColor: BabyTheme.background,
            bottomNavigationBar: const BannerAdWidget(),
            body: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(
                  context,
                  isBabyMode,
                  babyService,
                  l10n,
                  birthDate,
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        if (isBabyMode) ...[
                          Hero(
                            tag: 'baby_summary',
                            child: _buildBabySummary(
                              context,
                              l10n,
                              babyName,
                              birthDate,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildSocialHub(context, l10n),
                          const SizedBox(height: 32),
                          SectionHeader(title: l10n.babyTrackers),
                          const SizedBox(height: 16),
                          _buildTrackerGrid(context, l10n),
                          const SizedBox(height: 32),
                          SectionHeader(title: l10n.developmentAndMemories),
                          const SizedBox(height: 16),
                          _buildDevelopmentRow(context, l10n),
                          const SizedBox(height: 32),
                          SectionHeader(title: l10n.health),
                          const SizedBox(height: 16),
                          _buildHealthGrid(context, l10n),
                        ] else ...[
                          _buildPregnancyTransitionCard(
                            context,
                            babyService,
                            l10n,
                            birthDate,
                          ),
                        ],
                        const SizedBox(height: 32),
                        SectionHeader(title: l10n.forMothers),
                        const SizedBox(height: 16),
                        _buildMomTools(context, l10n),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSliverAppBar(
    BuildContext context,
    bool isBabyMode,
    BabyTrackerService service,
    AppLocalizations l10n,
    DateTime? birthDate,
  ) {
    return SliverAppBar(
      expandedHeight: 120.0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 24, bottom: 16, right: 100),
        title: Text(
          isBabyMode ? l10n.babyMode : 'Mom & Baby',
          style: BabyTheme.theme.textTheme.titleLarge?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: false,
      ),
      actions: [
        GestureDetector(
          onTap: () =>
              _handleModeToggle(context, service, isBabyMode, l10n, birthDate),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isBabyMode
                  ? BabyTheme.primary.withOpacity(0.15)
                  : Colors.grey.withOpacity(0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isBabyMode
                    ? BabyTheme.primary
                    : Colors.grey.withOpacity(0.2),
                width: 2,
              ),
              boxShadow: isBabyMode
                  ? [
                      BoxShadow(
                        color: BabyTheme.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.child_care_rounded,
                  color: isBabyMode
                      ? BabyTheme.primary
                      : BabyTheme.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    l10n.mode,
                    style: const TextStyle(
                      color: BabyTheme.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.stars_rounded, color: Colors.amber, size: 24),
          onPressed: () => Navigator.pushNamed(context, '/premium'),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 40),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Future<void> _handleModeToggle(
    BuildContext context,
    BabyTrackerService service,
    bool isBabyMode,
    AppLocalizations l10n,
    DateTime? birthDate,
  ) async {
    if (isBabyMode) {
      _showModeSwitchDialog(context, service, true, l10n, null);
    } else {
      if (birthDate == null) {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime.now().subtract(const Duration(days: 365 * 2)),
          lastDate: DateTime.now(),
          helpText: l10n.selectBirthDate,
        );
        if (picked != null) {
          await service.activateBabyMode(picked);
        }
      } else {
        _showModeSwitchDialog(context, service, false, l10n, birthDate);
      }
    }
  }

  Widget _buildSocialHub(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: PremiumCard(
                onTap: () => Navigator.pushNamed(context, '/social-feed'),
                color: BabyTheme.primary.withOpacity(0.05),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(
                      Icons.auto_awesome_motion_rounded,
                      color: BabyTheme.primary,
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.moments,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      l10n.socialFeed,
                      style: const TextStyle(
                        color: BabyTheme.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PremiumCard(
                onTap: () => Navigator.pushNamed(context, '/tiktok-feed'),
                color: Colors.black,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(
                      Icons.play_circle_fill_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.reels,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      l10n.videoFeed,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTrendingBanner(context, l10n),
      ],
    );
  }

  Widget _buildTrendingBanner(BuildContext context, AppLocalizations l10n) {
    return PremiumCard(
      onTap: () => Navigator.pushNamed(context, '/social-feed'),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.orangeAccent,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.seeWhatsHappening,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildBabySummary(
    BuildContext context,
    AppLocalizations l10n,
    String babyName,
    DateTime? birthDate,
  ) {
    final String ageLabel = birthDate != null
        ? BabyUtils.calculateAge(birthDate, l10n)
        : "";

    return PremiumCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          const ProgressRing(
            progress: 0.8,
            color: BabyTheme.primary,
            size: 80,
            strokeWidth: 8,
            centerWidget: Icon(
              Icons.child_care_rounded,
              color: BabyTheme.primary,
              size: 32,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$babyName ${ageLabel.isNotEmpty ? '• $ageLabel' : ''}",
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: BabyTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.todayInRoutine,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: BabyTheme.textSecondary,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  l10n.activitiesCount(4, 5),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/routine-planner'),
                  child: Text(
                    l10n.viewAgenda,
                    style: const TextStyle(
                      color: BabyTheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackerGrid(BuildContext context, AppLocalizations l10n) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _TrackerCard(
          title: l10n.feeding,
          subtitle: l10n.breastAndFormula,
          icon: Icons.restaurant_rounded,
          color: Colors.orangeAccent,
          route: '/feeding-tracker',
        ),
        _TrackerCard(
          title: l10n.sleep,
          subtitle: l10n.dailyLog,
          icon: Icons.bedtime_rounded,
          color: Colors.indigoAccent,
          route: '/sleep-tracker',
        ),
        _TrackerCard(
          title: l10n.diapers,
          subtitle: l10n.statistics,
          icon: Icons.child_care_rounded,
          color: Colors.tealAccent.shade700,
          route: '/diaper-tracker',
        ),
        _TrackerCard(
          title: l10n.breastfeeding,
          subtitle: l10n.milkInventory,
          icon: Icons.opacity_rounded,
          color: Colors.blueAccent,
          route: '/breastfeeding-assistant',
        ),
      ],
    );
  }

  Widget _buildDevelopmentRow(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _HealthToolCard(
                title: l10n.achievements,
                icon: Icons.emoji_events_rounded,
                color: Colors.amber,
                route: '/achievements',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _HealthToolCard(
                title: l10n.memories,
                icon: Icons.auto_stories_rounded,
                color: Colors.pinkAccent,
                route: '/memory-book',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _HealthToolCard(
          title: l10n.certificates,
          subtitle: l10n.generateMemories,
          icon: Icons.workspace_premium_rounded,
          color: Colors.deepPurpleAccent,
          route: '/milestone-certificates',
          isFullWidth: true,
        ),
      ],
    );
  }

  Widget _buildHealthGrid(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _HealthToolCard(
                title: l10n.growth,
                icon: Icons.straighten_rounded,
                color: Colors.blueAccent,
                route: '/growth-tracker',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _HealthToolCard(
                title: l10n.vaccines,
                icon: Icons.vaccines_rounded,
                color: Colors.purpleAccent,
                route: '/vaccine-manager',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _HealthToolCard(
          title: l10n.symptoms,
          subtitle: l10n.healthChecker,
          icon: Icons.medical_services_rounded,
          color: Colors.redAccent,
          route: '/symptom-checker',
          isFullWidth: true,
        ),
      ],
    );
  }

  Widget _buildMomTools(BuildContext context, AppLocalizations l10n) {
    return PremiumCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _MomToolTile(
            title: l10n.menstrualCycle,
            subtitle: l10n.calendar,
            icon: Icons.calendar_month_rounded,
            color: Colors.pink.shade300,
            route: '/menstrual-calendar',
          ),
          Divider(height: 1, color: Colors.grey.withOpacity(0.05)),
          _MomToolTile(
            title: l10n.mentalHealth,
            subtitle: l10n.epdsTest,
            icon: Icons.psychology_rounded,
            color: Colors.indigoAccent,
            route: '/postpartum-mental-health',
          ),
          Divider(height: 1, color: Colors.grey.withOpacity(0.05)),
          _MomToolTile(
            title: l10n.postpartumHealing,
            subtitle: l10n.recoveryTracking,
            icon: Icons.healing_rounded,
            color: Colors.green,
            route: '/recovery-tracker',
          ),
        ],
      ),
    );
  }

  Widget _buildPregnancyTransitionCard(
    BuildContext context,
    BabyTrackerService service,
    AppLocalizations l10n,
    DateTime? birthDate,
  ) {
    return PremiumCard(
      color: BabyTheme.primary,
      padding: const EdgeInsets.all(32),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.celebration_rounded,
              color: Colors.white,
              size: 56,
            ),
            const SizedBox(height: 24),
            Text(
              l10n.babyHasBeenBorn,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                if (birthDate == null) {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now().subtract(
                      const Duration(days: 365 * 2),
                    ),
                    lastDate: DateTime.now(),
                    helpText: l10n.selectBirthDate,
                  );
                  if (picked != null) {
                    await service.activateBabyMode(picked);
                  }
                } else {
                  await service.updateAppMode(AppMode.baby);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: BabyTheme.primary,
                minimumSize: const Size(double.infinity, 60),
              ),
              child: Text(
                l10n.startBabyMode,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showModeSwitchDialog(
    BuildContext context,
    BabyTrackerService service,
    bool currentlyInBabyMode,
    AppLocalizations l10n,
    DateTime? birthDate,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          currentlyInBabyMode ? l10n.backToPregnancy : l10n.startBabyModePrompt,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (!currentlyInBabyMode && birthDate == null) {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now().subtract(
                    const Duration(days: 365 * 2),
                  ),
                  lastDate: DateTime.now(),
                  helpText: l10n.selectBirthDate,
                );
                if (picked != null) {
                  await service.activateBabyMode(picked);
                }
              } else {
                service.updateAppMode(
                  currentlyInBabyMode ? AppMode.pregnancy : AppMode.baby,
                );
              }
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
  }
}

class _TrackerCard extends StatelessWidget {
  final String title, subtitle, route;
  final IconData icon;
  final Color color;
  const _TrackerCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
  @override
  Widget build(BuildContext context) => PremiumCard(
    onTap: () => Navigator.pushNamed(context, route),
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const Spacer(),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            color: BabyTheme.textSecondary,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

class _HealthToolCard extends StatelessWidget {
  final String title, route;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final bool isFullWidth;
  const _HealthToolCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
    this.subtitle,
    this.isFullWidth = false,
  });
  @override
  Widget build(BuildContext context) => PremiumCard(
    onTap: () => Navigator.pushNamed(context, route),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: BabyTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.grey),
      ],
    ),
  );
}

class _MomToolTile extends StatelessWidget {
  final String title, subtitle, route;
  final IconData icon;
  final Color color;
  const _MomToolTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () => Navigator.pushNamed(context, route),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    leading: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color),
    ),
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    subtitle: Text(
      subtitle,
      style: const TextStyle(fontSize: 12, color: BabyTheme.textSecondary),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: const Icon(Icons.chevron_right_rounded, size: 16),
  );
}
