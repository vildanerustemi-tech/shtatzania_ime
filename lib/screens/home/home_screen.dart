import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/data/pregnancy_data.dart';
import 'package:shtatzania_ime_new/models/week_data.dart';
import 'package:shtatzania_ime_new/screens/weeks/week_detail_screen.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/pregnancy_calculator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/widgets/countdown_card.dart';
import 'package:shtatzania_ime_new/widgets/floating_baby_image.dart';
import 'package:shtatzania_ime_new/data/baby_size_data.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  AudioPlayer? _player;
  Timer? _stopTimer;
  bool _hasPlayedInThisSession = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!_hasPlayedInThisSession) {
      _playWelcomeAudio();
    }
  }

  Future<void> _playWelcomeAudio() async {
    _hasPlayedInThisSession = true;
    try {
      if (_player != null) await _player?.dispose();
      _player = AudioPlayer();
      await _player?.setVolume(1.0);
      await _player?.play(AssetSource('audio/hi_mommy.mp3'));
      _stopTimer = Timer(const Duration(seconds: 8), () {
        if (mounted) _player?.stop();
      });
    } catch (e) {
      debugPrint("Welcome audio playback failed: $e");
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopTimer?.cancel();
    _player?.stop();
    _player?.dispose();
    super.dispose();
  }
  // 🔥 PREMIUM BUTTON
  Widget _buildAllToolsButton(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.95, end: 1.0),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, '/tools'),
        child: Container(
          width: double.infinity,
          height: 78,
          margin: const EdgeInsets.only(top: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primaryColor, Color(0xFFF8C6D9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.30),
                blurRadius: 22,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.grid_view_rounded, color: Colors.white, size: 28),
              SizedBox(width: 14),
              Text(
                'Të gjitha mjetet',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: StreamBuilder<User?>(
        stream: authService.authStateChanges,
        builder: (context, authSnapshot) {
          if (authSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = authSnapshot.data;
          if (user == null) {
            return const Center(child: Text('Ju lutem kyçuni përsëri'));
          }

          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              DateTime? lmpDate;
              String userName = 'Nënë';
              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                if (data['lmpDate'] != null) {
                  lmpDate = (data['lmpDate'] as Timestamp).toDate();
                }
                userName = data['fullName'] ?? data['displayName'] ?? 'Nënë';
              }

              if (lmpDate == null) {
                return _buildSetupView(context);
              }

              final calculation = PregnancyCalculator.calculate(lmpDate);
              final weekData = PregnancyData.weeks[calculation.week - 1];

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    toolbarHeight: 60,
                    pinned: true,
                    backgroundColor: AppTheme.backgroundColor,
                    surfaceTintColor: AppTheme.backgroundColor,
                    elevation: 0,
                    automaticallyImplyLeading: false,
                    centerTitle: false,
                    title: const Text(
                      'SHTATZANIA IME',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primaryColor,
                        letterSpacing: 2.0,
                      ),
                    ),
                    actions: [
                      _buildHeaderAction(context, Icons.notifications_none_rounded, '/reminders'),
                      _buildHeaderAction(context, Icons.favorite_border_rounded, '/favorites'),
                      const SizedBox(width: 20),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildGreeting(context, userName),
                          const SizedBox(height: 12),
                          _buildCurrentWeekCard(context, calculation, weekData),
                          const SizedBox(height: 16),
                          CountdownCard(dueDate: calculation.dueDate),
                          const SizedBox(height: 32),
                          _buildSectionHeader(
                            context,
                            'Mjetet e Shpejta',
                            onTap: () => Navigator.pushNamed(context, '/tools'),
                          ),
                          const SizedBox(height: 16),
                          _buildQuickActions(context),
                          const SizedBox(height: 24),
                          _buildAIAndForumCards(context),
                          const SizedBox(height: 24),
                          const BannerAdWidget(),
                          const SizedBox(height: 32),
                          _buildSectionHeader(context, 'Zhvillimi i Bebes'),
                          const SizedBox(height: 16),
                          _buildBabyGrowthCard(context, weekData),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildGreeting(BuildContext context, String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mirë se erdhe,',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppTheme.textSecondary.withOpacity(0.8),
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        Text(
          '$name!',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: AppTheme.textPrimary,
            letterSpacing: -1.0,
            height: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderAction(BuildContext context, IconData icon, String route) {
    return Container(
      margin: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppTheme.textPrimary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: AppTheme.textPrimary, size: 20),
        onPressed: () => Navigator.pushNamed(context, route),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildSetupView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.calendar_month_rounded, size: 64, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 32),
            Text(
              'Mirësevini!',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Për të filluar ndjekjen, ju lutem vendosni datën e fundit të menstruacioneve.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/calculator'),
              child: const Text('Vendos datën e LMP'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentWeekCard(BuildContext context, PregnancyResult calc, WeekData data) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, Color(0xFFF8C6D9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Java ${calc.week}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.5,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Dita ${calc.day}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  height: 8,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: (calc.week / 40).clamp(0.0, 1.0),
                    alignment: Alignment.centerLeft,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, color: Colors.white.withOpacity(0.8), size: 14),
                    const SizedBox(width: 8),
                    Text(
                      'Lindja: ${calc.dueDate.day}/${calc.dueDate.month}/${calc.dueDate.year}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: -8,
            bottom: 0,
            child: Opacity(
              opacity: 1.0,
              child: FloatingBabyImage(week: data.week),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, {VoidCallback? onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 19, fontWeight: FontWeight.w800)),
        if (onTap != null)
          TextButton(
            onPressed: onTap,
            child: const Text(
              'Të gjitha →',
              style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.82,
      children: [
        _buildActionItem(context, 'Kamera', '/photos', 'camera'),
        _buildActionItem(context, 'Pesha', '/weight', 'weight'),
        _buildActionItem(context, 'Tensioni', '/bp', 'blood_pressure'),
        _buildActionItem(context, 'Kujtesa', '/reminders', 'reminder'),
        _buildActionItem(context, 'Kalkulator', '/calculator', 'calculator_pregnancy'),
        _buildActionItem(context, 'Shkelmimet', '/kick-counter', 'kick_counter'),
        _buildActionItem(context, 'Ovulimi', '/ovulation', 'ovulation'),
        _buildActionItem(context, 'Glukoza', '/glucose', 'glucose'),
      ],
    );
  }

  Widget _buildActionItem(BuildContext context, String label, String route, String iconName) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Center(
                child: Image.asset(
                  'assets/icon/3d/$iconName.png',
                  height: 38,
                  width: 38,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.apps, color: AppTheme.primaryColor),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAIAndForumCards(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildSmallFeatureCard(
            context,
            'Pyet AI',
            'Asistenti juaj AI',
            Icons.auto_awesome_rounded,
            const Color(0xFF918AEC),
                () => Navigator.pushNamed(context, '/ai-chat'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSmallFeatureCard(
            context,
            'Forumi',
            'Komuniteti',
            Icons.people_alt_rounded,
            const Color(0xFFFBA85C),
                () => Navigator.pushNamed(context, '/forum'),
          ),
        ),
      ],
    );
  }

  Widget _buildSmallFeatureCard(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.softCardDecoration.copyWith(
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, 8),
              )
            ]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 4),
            Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textSecondary.withOpacity(0.8))),
          ],
        ),
      ),
    );
  }

  Widget _buildBabyGrowthCard(BuildContext context, WeekData data) {
    final int displayWeek = data.week.clamp(1, 40);

    return Container(
      decoration: AppTheme.softCardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => WeekDetailScreen(weekData: data)),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Image.asset(
                        'assets/fruits/week_$displayWeek.png',
                        width: 56,
                        height: 56,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.child_care, size: 40, color: AppTheme.primaryColor),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Java ${data.week}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primaryColor),
                          ),
                          Text(
                            'Bebi është sa një ${babySizeNames[displayWeek] ?? ""}',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textTertiary),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoItem(Icons.monitor_weight_outlined, 'Pesha', '~${data.babyWeight}'),
                      Container(width: 1.5, height: 25, color: AppTheme.textTertiary.withOpacity(0.2)),
                      _buildInfoItem(Icons.straighten_rounded, 'Gjatësia', '~${data.babyLength}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppTheme.textSecondary.withOpacity(0.6)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 11, color: AppTheme.textSecondary.withOpacity(0.8), fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
      ],
    );
  }
}