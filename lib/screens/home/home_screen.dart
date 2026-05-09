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

class _HomeScreenState extends State<HomeScreen> {
  AudioPlayer? _player;
  bool _audioPlayed = false;
  Timer? _stopTimer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playWelcomeAudio();
    });
  }

  Future<void> _playWelcomeAudio() async {
    if (_audioPlayed) return;

    try {
      _audioPlayed = true;

      _player = AudioPlayer();

      // SIMPLE & SAFE (iOS + Android)
      await _player!.setVolume(1.0);

      await _player!.play(
        AssetSource('audio/hi_mommy.mp3'),
      );

      _stopTimer = Timer(const Duration(seconds: 8), () {
        _player?.stop();
      });

    } catch (e) {
      debugPrint("Audio error: $e");
    }
  }

  @override
  void dispose() {
    _stopTimer?.cancel();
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

                final calculation =
                PregnancyCalculator.calculate(lmpDate);
                final weekData =
                PregnancyData.weeks[calculation.week - 1];

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverAppBar(
                      expandedHeight: 120,
                      floating: false,
                      pinned: true,
                      backgroundColor: AppTheme.backgroundColor,
                      flexibleSpace: const FlexibleSpaceBar(
                        title: Text('Shtatzania Ime'),
                        titlePadding: EdgeInsets.only(left: 20, bottom: 20),
                      ),
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            _buildCurrentWeekCard(context, calculation, weekData),
                            const SizedBox(height: 16),
                            CountdownCard(dueDate: calculation.dueDate),
                            const SizedBox(height: 32),
                            const BannerAdWidget(),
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

  Widget _buildSetupView(BuildContext context) {
    return const Center(
      child: Text('Vendos datën e LMP'),
    );
  }

  Widget _buildCurrentWeekCard(
      BuildContext context,
      dynamic calc,
      WeekData data,
      ) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.pink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Java ${calc.week}',
              style: const TextStyle(color: Colors.white, fontSize: 28)),
          const SizedBox(height: 10),
          Text('Dita ${calc.day}',
              style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}