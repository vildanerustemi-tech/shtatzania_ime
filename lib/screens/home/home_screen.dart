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
import 'dart:io' show Platform;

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

    // Luaj audion vetëm nëse nuk është luajtur në këtë sesion
    if (!_hasPlayedInThisSession) {
      _playWelcomeAudio();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Audio NUK luan kur kthehesh nga sfondi
    }
  }

  Future<void> _playWelcomeAudio() async {
    _hasPlayedInThisSession = true;

    try {
      if (_player != null) {
        await _player?.dispose();
      }

      _player = AudioPlayer();

      // Vendos volumin në maksimum
      await _player?.setVolume(1.0);

      // Përdor AudioPlayer me source të saktë
      await _player?.play(
        AssetSource('audio/welcome_audio.mp3'),
      );

      // Stop audio automatically after 8 seconds
      _stopTimer = Timer(const Duration(seconds: 8), () {
        if (mounted) {
          _player?.stop();
        }
      });
    } catch (e) {
      debugPrint("Welcome audio playback failed: $e");
      // Nëse dështon, provo një herë tjetër pas 2 sekondash
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _player != null) {
          try {
            _player?.play(AssetSource('audio/welcome_audio.mp3'));
          } catch (e) {
            debugPrint("Retry audio failed: $e");
          }
        }
      });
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

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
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
                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  if (data['lmpDate'] != null) {
                    lmpDate = (data['lmpDate'] as Timestamp).toDate();
                  }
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
                      expandedHeight: 120.0,
                      floating: false,
                      pinned: true,
                      backgroundColor: AppTheme.backgroundColor,
                      surfaceTintColor: Colors.transparent,
                      flexibleSpace: FlexibleSpaceBar(
                        title: const Text(
                          'Shtatzania Ime',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        centerTitle: false,
                        titlePadding: const EdgeInsets.only(left: 20, bottom: 20),
                      ),
                      actions: [
                        _buildHeaderAction(context, Icons.notifications_none_rounded, '/reminders'),
                        _buildHeaderAction(context, Icons.favorite_border_rounded, '/favorites'),
                        const SizedBox(width: 8),
                      ],
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            _buildCurrentWeekCard(context, calculation, weekData),
                            const SizedBox(height: 16),
                            CountdownCard(dueDate: calculation.dueDate),
                            const SizedBox(height: 32),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildSectionTitle(context, 'Mjetet kryesore'),
                                TextButton(
                                  onPressed: () => Navigator.pushNamed(context, '/tools'),
                                  child: const Text('Të gjitha →', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildQuickActions(context),
                            const SizedBox(height: 24),
                            const _AllToolsButton(),
                            const SizedBox(height: 32),
                            _buildAIAndForumCards(context),
                            const SizedBox(height: 32),
                            const BannerAdWidget(),
                            const SizedBox(height: 32),
                            _buildSectionTitle(context, 'Zhvillimi i Bebes'),
                            const SizedBox(height: 20),
                            _buildBabyGrowthCard(context, weekData),
                            const SizedBox(height: 120),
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

  Widget _buildHeaderAction(BuildContext context, IconData icon, String route) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: AppTheme.textPrimary, size: 24),
        onPressed: () => Navigator.pushNamed(context, route),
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
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.calendar_today_rounded, size: 64, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 32),
            const Text(
              'Mirësevini në udhëtimin tuaj!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Për të ndjekur shtatzaninë tuaj, ju lutem vendosni datën e fundit të menstruacioneve.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/calculator'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(220, 56),
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: const Text('Vendos datën e LMP', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentWeekCard(BuildContext context, PregnancyResult calc, WeekData data) {
    return Stack(
      clipBehavior: Clip.antiAlias,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primaryColor, AppTheme.accentColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.3),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Java ${calc.week}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              Text(
                'Dita ${calc.day}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 28),
              Container(
                height: 10,
                width: MediaQuery.of(context).size.width * 0.45,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: FractionallySizedBox(
                  widthFactor: (calc.week / 40).clamp(0.0, 1.0),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.event_note_rounded, color: Colors.white.withOpacity(0.8), size: 16),
                  const SizedBox(width: 8),
                  Text(
                    '${calc.dueDate.day}/${calc.dueDate.month}/${calc.dueDate.year}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          right: 5,
          top: 15,
          child: FloatingBabyImage(week: data.week),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppTheme.textPrimary,
        letterSpacing: -0.5,
      ),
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
        _buildActionItem(context, 'Kamera', '/photos'),
        _buildActionItem(context, 'Pesha', '/weight'),
        _buildActionItem(context, 'Glukoza', '/glucose'),
        _buildActionItem(context, 'Tensioni', '/bp'),
        _buildActionItem(context, 'Kujtesa', '/reminders'),
        _buildActionItem(context, 'Kalkulator', '/calculator'),
        _buildActionItem(context, 'Shkelmimet', '/kick-counter'),
        _buildActionItem(context, 'Ovulimi', '/ovulation'),
      ],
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
            Icons.assistant_rounded,
            const Color(0xFF6C63FF),
                () => Navigator.pushNamed(context, '/ai-chat'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSmallFeatureCard(
            context,
            'Forumi',
            'Komuniteti',
            Icons.forum_rounded,
            const Color(0xFFFF9F43),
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
        decoration: AppTheme.soft3DCardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppTheme.textPrimary)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem(BuildContext context, String label, String route) {
    return Column(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.8),
                  blurRadius: 10,
                  offset: const Offset(-3, -3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.pushNamed(context, route),
                borderRadius: BorderRadius.circular(22),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Image.asset(
                      'assets/icon/3d/${_getIconName(label)}.png',
                      height: 48,
                      width: 48,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.miscellaneous_services, color: AppTheme.primaryColor),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String _getIconName(String label) {
    switch (label) {
      case 'Kamera': return 'camera';
      case 'Pesha': return 'weight';
      case 'Glukoza': return 'glucose';
      case 'Tensioni': return 'blood_pressure';
      case 'Kujtesa': return 'reminder';
      case 'Kalkulator': return 'calculator_pregnancy';
      case 'Shkelmimet': return 'kick_counter';
      case 'Ovulimi': return 'ovulation';
      default: return 'app_icon';
    }
  }

  Widget _buildBabyGrowthCard(BuildContext context, WeekData data) {
    final int displayWeek = data.week.clamp(1, 40);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => WeekDetailScreen(weekData: data)),
            );
          },
          borderRadius: BorderRadius.circular(28),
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
                        width: 60,
                        height: 60,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.child_care_rounded, size: 40, color: AppTheme.primaryColor),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Java ${data.week}',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
                          ),
                          Text(
                            'Bebi është sa një ${babySizeNames[displayWeek] ?? ""}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(height: 1),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildInfoItem(Icons.monitor_weight_outlined, 'Pesha', '~${data.babyWeight}'),
                    _buildInfoItem(Icons.straighten_rounded, 'Gjatësia', '~${data.babyLength}'),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      'Lexo detajet e javës →',
                      style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w700),
                    ),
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
        Icon(icon, size: 20, color: AppTheme.textSecondary.withOpacity(0.6)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
      ],
    );
  }
}

class _AllToolsButton extends StatefulWidget {
  const _AllToolsButton();

  @override
  State<_AllToolsButton> createState() => _AllToolsButtonState();
}

class _AllToolsButtonState extends State<_AllToolsButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        Navigator.pushNamed(context, '/tools');
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              colors: [AppTheme.primaryColor, Color(0xFFF4C2D7), AppTheme.primaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.primaryColor.withBlue(210).withRed(240),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Të gjitha mjetet',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                        ),
                      ),
                      Text(
                        'Zbuloni më shumë mjete ndihmëse',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}