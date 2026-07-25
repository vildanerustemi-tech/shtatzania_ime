import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class MomBabyScreen extends StatelessWidget {
  const MomBabyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final babyService = BabyTrackerService();

    return Theme(
      data: BabyTheme.theme,
      child: StreamBuilder<AppMode>(
        stream: babyService.watchAppMode(),
        builder: (context, snapshot) {
          final mode = snapshot.data ?? AppMode.pregnancy;
          final isBabyMode = mode == AppMode.baby;

          return Scaffold(
            backgroundColor: BabyTheme.background,
            body: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(context, isBabyMode, babyService),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        if (isBabyMode) ...[
                          Hero(tag: 'baby_summary', child: _buildBabySummary(context)),
                          const SizedBox(height: 24),
                          _buildSocialHub(context),
                          const SizedBox(height: 32),
                          const SectionHeader(title: 'Gjurmuesit e Bebes'),
                          const SizedBox(height: 16),
                          _buildTrackerGrid(context),
                          const SizedBox(height: 32),
                          const SectionHeader(title: 'Zhvillimi & Kujtimet'),
                          const SizedBox(height: 16),
                          _buildDevelopmentRow(context),
                          const SizedBox(height: 32),
                          const SectionHeader(title: 'Shëndeti'),
                          const SizedBox(height: 16),
                          _buildHealthGrid(context),
                        ] else ...[
                          _buildPregnancyTransitionCard(context, babyService),
                        ],
                        const SizedBox(height: 32),
                        const SectionHeader(title: 'Për Nënat'),
                        const SizedBox(height: 16),
                        _buildMomTools(context),
                        const SizedBox(height: 40),
                        const BannerAdWidget(),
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

  Widget _buildSliverAppBar(BuildContext context, bool isBabyMode, BabyTrackerService service) {
    return SliverAppBar(
      expandedHeight: 120.0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 24, bottom: 16, right: 100), // Added right padding to avoid overlap with actions
        title: Text(
          isBabyMode ? 'Baby Mode' : 'Mom & Baby',
          style: BabyTheme.theme.textTheme.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.w900),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: false,
      ),
      actions: [
        GestureDetector(
          onTap: () => _showModeSwitchDialog(context, service, isBabyMode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isBabyMode ? BabyTheme.primary.withOpacity(0.15) : Colors.grey.withOpacity(0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isBabyMode ? BabyTheme.primary : Colors.grey.withOpacity(0.2),
                width: 2,
              ),
              boxShadow: isBabyMode ? [
                BoxShadow(
                  color: BabyTheme.primary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ] : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.child_care_rounded,
                  color: isBabyMode ? BabyTheme.primary : BabyTheme.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 4),
                const Flexible(
                  child: Text(
                    'Mode',
                    style: TextStyle(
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

  Widget _buildSocialHub(BuildContext context) {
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
                    const Icon(Icons.auto_awesome_motion_rounded, color: BabyTheme.primary, size: 32),
                    const SizedBox(height: 12),
                    const Text(
                      'Moments',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Social Feed',
                      style: TextStyle(color: BabyTheme.textSecondary, fontSize: 12),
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
                child: const Column(
                  children: [
                    Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 32),
                    SizedBox(height: 12),
                    Text(
                      'Reels',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Video Feed',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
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
        _buildTrendingBanner(context),
      ],
    );
  }

  Widget _buildTrendingBanner(BuildContext context) {
    return PremiumCard(
      onTap: () => Navigator.pushNamed(context, '/social-feed'),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Colors.orangeAccent, shape: BoxShape.circle),
            child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Shiko çfarë po ndodh në komunitet...',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildBabySummary(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          const ProgressRing(
            progress: 0.8,
            color: BabyTheme.primary,
            size: 80,
            strokeWidth: 8,
            centerWidget: Icon(Icons.child_care_rounded, color: BabyTheme.primary, size: 32),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sot në rutinë',
                  style: TextStyle(fontWeight: FontWeight.w700, color: BabyTheme.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Text(
                  '4/5 aktivitete',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/routine-planner'),
                  child: const Text(
                    'Shiko agjendën →',
                    style: TextStyle(color: BabyTheme.primary, fontWeight: FontWeight.bold, fontSize: 13),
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

  Widget _buildTrackerGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _TrackerCard(title: 'Ushqyerja', subtitle: 'Gjiri & Formulë', icon: Icons.restaurant_rounded, color: Colors.orangeAccent, route: '/feeding-tracker'),
        _TrackerCard(title: 'Gjumi', subtitle: 'Logu i ditës', icon: Icons.bedtime_rounded, color: Colors.indigoAccent, route: '/sleep-tracker'),
        _TrackerCard(title: 'Pelenat', subtitle: 'Statistikat', icon: Icons.child_care_rounded, color: Colors.tealAccent.shade700, route: '/diaper-tracker'),
        _TrackerCard(title: 'Gjidhënia', subtitle: 'Inventari i qumështit', icon: Icons.opacity_rounded, color: Colors.blueAccent, route: '/breastfeeding-assistant'),
      ],
    );
  }

  Widget _buildDevelopmentRow(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _HealthToolCard(title: 'Arritjet', icon: Icons.emoji_events_rounded, color: Colors.amber, route: '/milestones')),
            const SizedBox(width: 16),
            Expanded(child: _HealthToolCard(title: 'Kujtimet', icon: Icons.auto_stories_rounded, color: Colors.pinkAccent, route: '/memory-book')),
          ],
        ),
        const SizedBox(height: 16),
        _HealthToolCard(title: 'Certifikatat', subtitle: 'Gjenero kujtime', icon: Icons.workspace_premium_rounded, color: Colors.deepPurpleAccent, route: '/milestone-certificates', isFullWidth: true),
      ],
    );
  }

  Widget _buildHealthGrid(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _HealthToolCard(title: 'Rritja', icon: Icons.straighten_rounded, color: Colors.blueAccent, route: '/growth-tracker')),
            const SizedBox(width: 16),
            Expanded(child: _HealthToolCard(title: 'Vaksinat', icon: Icons.vaccines_rounded, color: Colors.purpleAccent, route: '/vaccine-manager')),
          ],
        ),
        const SizedBox(height: 16),
        _HealthToolCard(title: 'Simptomat', subtitle: 'Kontrolluesi i shëndetit', icon: Icons.medical_services_rounded, color: Colors.redAccent, route: '/symptom-checker', isFullWidth: true),
      ],
    );
  }

  Widget _buildMomTools(BuildContext context) {
    return PremiumCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _MomToolTile(title: 'Cikli Menstrual', subtitle: 'Kalendari', icon: Icons.calendar_month_rounded, color: Colors.pink.shade300, route: '/menstrual-calendar'),
          Divider(height: 1, color: Colors.grey.withOpacity(0.05)),
          _MomToolTile(title: 'Shëndeti Mental', subtitle: 'Testi EPDS', icon: Icons.psychology_rounded, color: Colors.indigoAccent, route: '/postpartum-mental-health'),
          Divider(height: 1, color: Colors.grey.withOpacity(0.05)),
          _MomToolTile(title: 'Shërimi pas Lindjes', subtitle: 'Ndjekja e rimëkëmbjes', icon: Icons.healing_rounded, color: Colors.green, route: '/recovery-tracker'),
        ],
      ),
    );
  }

  Widget _buildPregnancyTransitionCard(BuildContext context, BabyTrackerService service) {
    return PremiumCard(
      color: BabyTheme.primary,
      padding: const EdgeInsets.all(32),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.celebration_rounded, color: Colors.white, size: 56),
            const SizedBox(height: 24),
            const Text(
              'Bebja ka lindur?',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => service.updateAppMode(AppMode.baby),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: BabyTheme.primary, minimumSize: const Size(double.infinity, 60)),
              child: const Text('Fillo Mode Bebi', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }

  void _showModeSwitchDialog(BuildContext context, BabyTrackerService service, bool currentlyInBabyMode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(currentlyInBabyMode ? 'Kthehu në Shtatzëni?' : 'Fillo Mode Bebi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anulo')),
          TextButton(onPressed: () {
            service.updateAppMode(currentlyInBabyMode ? AppMode.pregnancy : AppMode.baby);
            Navigator.pop(context);
          }, child: const Text('Konfirmo')),
        ],
      ),
    );
  }
}

class _TrackerCard extends StatelessWidget {
  final String title, subtitle, route;
  final IconData icon;
  final Color color;
  const _TrackerCard({required this.title, required this.subtitle, required this.icon, required this.color, required this.route});
  @override
  Widget build(BuildContext context) => PremiumCard(
    onTap: () => Navigator.pushNamed(context, route),
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 24)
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
          style: const TextStyle(fontSize: 11, color: BabyTheme.textSecondary, fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        )
      ]
    )
  );
}

class _HealthToolCard extends StatelessWidget {
  final String title, route;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final bool isFullWidth;
  const _HealthToolCard({required this.title, required this.icon, required this.color, required this.route, this.subtitle, this.isFullWidth = false});
  @override
  Widget build(BuildContext context) => PremiumCard(
    onTap: () => Navigator.pushNamed(context, route),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 24)
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(fontSize: 11, color: BabyTheme.textSecondary, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
            ]
          )
        ),
        const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.grey)
      ]
    )
  );
}

class _MomToolTile extends StatelessWidget {
  final String title, subtitle, route;
  final IconData icon;
  final Color color;
  const _MomToolTile({required this.title, required this.subtitle, required this.icon, required this.color, required this.route});
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () => Navigator.pushNamed(context, route),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    leading: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: color)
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
    trailing: const Icon(Icons.chevron_right_rounded, size: 16)
  );
}
