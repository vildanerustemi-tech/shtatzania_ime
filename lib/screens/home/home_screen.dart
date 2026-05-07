import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:moja_bremenost/data/pregnancy_data.dart';
import 'package:moja_bremenost/models/week_data.dart';
import 'package:moja_bremenost/screens/weeks/week_detail_screen.dart';
import 'package:moja_bremenost/services/auth_service.dart';
import 'package:moja_bremenost/services/pregnancy_calculator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';
import 'package:moja_bremenost/data/baby_size_data.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:moja_bremenost/screens/tools_screen.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:moja_bremenost/screens/baby_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _hasPlayedOnce = false;

  @override
  void initState() {
    super.initState();
    _playWelcomeAudio();
  }

  Future<void> _playWelcomeAudio() async {
    if (_hasPlayedOnce) return;

    final prefs = await SharedPreferences.getInstance();
    final bool soundEnabled = prefs.getBool('welcome_sound_enabled') ?? true;

    if (soundEnabled) {
      try {
        await _audioPlayer.play(AssetSource('audio/hi_mommy.mp3'));
        _hasPlayedOnce = true;
      } catch (e) {
        debugPrint("Error playing welcome audio: $e");
      }
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return Scaffold(
      body: SafeArea(
        top: false,
        child: StreamBuilder<User?>(
          stream: authService.authStateChanges,
          builder: (context, authSnapshot) {
            if (authSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final user = authSnapshot.data;
            if (user == null) {
              return const Center(child: Text('Ве молиме најавете се повторно'));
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
                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  if (data['lmpDate'] != null) {
                    lmpDate = (data['lmpDate'] as Timestamp).toDate();
                  }
                }

                if (lmpDate == null) return _buildSetupView(context);

                final calculation = PregnancyCalculator.calculate(lmpDate);
                final weekData = PregnancyData.weeks[calculation.week - 1];

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    _buildAppBar(context),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 12),
                            _buildAnimatedPregnancyHeader(context, calculation),
                            const SizedBox(height: 24),
                            _buildBabyGrowthCard(context, weekData),
                            const SizedBox(height: 32),
                            _buildSectionHeader(context, 'Брзи акции', null),
                            const SizedBox(height: 16),
                            _buildQuickActionsGrid(context, calculation),
                            const SizedBox(height: 32),
                            _buildSeeAllToolsButton(context),
                            const SizedBox(height: 32),
                            const BannerAdWidget(),
                            const SizedBox(height: 40),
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
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 100.0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Моја Бременост',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w900,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
      ),
      actions: [
        _buildCircleAction(context, Icons.notifications_none_rounded, '/reminders'),
        _buildCircleAction(context, Icons.favorite_border_rounded, '/favorites'),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, VoidCallback? onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF4A4A4A)),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: Text('Види ги сите', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }

  Widget _buildAnimatedPregnancyHeader(BuildContext context, PregnancyResult calc) {
    final remainingDays = calc.dueDate.difference(DateTime.now()).inDays;
    final dueDateFormatted = DateFormat('dd.MM.yyyy').format(calc.dueDate);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withOpacity(0.85),
            const Color(0xFFFBBCCB),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Недела ${calc.week}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'Ден ${calc.day}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                _buildHeaderInfoRow(Icons.calendar_today_rounded, 'Термин: $dueDateFormatted'),
                _buildHeaderInfoRow(Icons.timer_outlined, 'Останати $remainingDays дена'),
              ],
            ),
          ),
          _AnimatedBabyVisual(week: calc.week, size: 100),
        ],
      ),
    );
  }

  Widget _buildHeaderInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white70),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context, PregnancyResult calculation) {
    final List<Map<String, dynamic>> quickActions = [
      {'label': 'Камера', 'icon': 'camera', 'route': '/photos'},
      {'label': 'Калкулатор', 'icon': 'calculator_pregnancy', 'route': '/calculator'},
      {'label': 'Овулација', 'icon': 'ovulation', 'route': '/ovulation'},
      {'label': 'Глукоза', 'icon': 'glucose', 'route': '/glucose'},
      {'label': 'Тежина', 'icon': 'weight', 'route': '/weight'},
      {'label': 'Притисок', 'icon': 'blood_pressure', 'route': '/bp'},
      {'label': 'Потсетници', 'icon': 'reminder', 'route': '/reminders'},
      {'label': 'Киксови', 'icon': 'kick_counter', 'route': '/kick-counter'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: quickActions.length,
      itemBuilder: (context, index) {
        final action = quickActions[index];
        return _buildSmallActionCard(context, action['label'], action['icon'], action['route']);
      },
    );
  }

  Widget _buildSmallActionCard(BuildContext context, String label, String icon, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              padding: const EdgeInsets.all(2), // MINIMAL PADDING for ICON SIZE MAX
              child: Image.asset(
                'assets/icon/3d/$icon.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Color(0xFF6E5560),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSeeAllToolsButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ToolsScreen()),
          ),
          borderRadius: BorderRadius.circular(20),
          child: const Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.grid_view_rounded, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Сите алатки',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCircleAction(BuildContext context, IconData icon, String route) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: IconButton(icon: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22), onPressed: () => Navigator.pushNamed(context, route)),
    );
  }

  Widget _buildBabyGrowthCard(BuildContext context, WeekData data) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => BabyScreen(initialWeek: data.week)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Image.asset('assets/fruits/week_${data.week.clamp(1, 40)}.png', width: 65, height: 65),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Развој на бебето',
                        style: TextStyle(
                          fontSize: 13, 
                          fontWeight: FontWeight.w700, 
                          color: Colors.grey[500],
                          letterSpacing: 0.5
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Големина: ${babySizeNames[data.week] ?? ""}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF4A4A4A)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Тежина: ~${data.babyWeight} | Должина: ~${data.babyLength}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Theme.of(context).colorScheme.primary.withOpacity(0.4)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSetupView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.child_friendly_rounded, size: 80, color: Theme.of(context).colorScheme.primary.withOpacity(0.5)),
          const SizedBox(height: 24),
          const Text('Започнете со следење!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: () => Navigator.pushNamed(context, '/calculator'), child: const Text('Внеси датум')),
        ],
      ),
    );
  }
}

class _AnimatedBabyVisual extends StatefulWidget {
  final int week;
  final double size;
  const _AnimatedBabyVisual({required this.week, this.size = 140});

  @override
  State<_AnimatedBabyVisual> createState() => _AnimatedBabyVisualState();
}

class _AnimatedBabyVisualState extends State<_AnimatedBabyVisual> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int displayWeek = widget.week.clamp(1, 40);
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double angle = _controller.value * 2 * math.pi;
        final double x = math.cos(angle) * 8;
        final double y = math.sin(angle) * 8;
        final double scale = 1.0 + (math.sin(angle * 2) * 0.05);

        return Transform.translate(
          offset: Offset(x, y),
          child: Transform.scale(
            scale: scale,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.15),
                    blurRadius: 40,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/week_$displayWeek.png',
                width: widget.size,
                height: widget.size,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.child_care_rounded, size: 80, color: Colors.white70),
              ),
            ),
          ),
        );
      },
    );
  }
}
