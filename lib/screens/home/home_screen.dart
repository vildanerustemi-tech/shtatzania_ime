import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/data/pregnancy_data.dart';
import 'package:shtatzania_ime_new/models/week_data.dart';
import 'package:shtatzania_ime_new/screens/weeks/week_detail_screen.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/pregnancy_calculator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/utils/week_image_mapper.dart';
import 'package:shtatzania_ime_new/data/baby_size_data.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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

            if (authSnapshot.hasError) {
              return Center(
                child: Text('Gabim në autentikim: ${authSnapshot.error}'),
              );
            }

            final user = authSnapshot.data;

            if (user == null) {
              return const Center(
                child: Text('Ju lutem kyçuni përsëri'),
              );
            }

            return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Gabim: ${snapshot.error}'));
                }

                final doc = snapshot.data;
                final data = doc?.data();

                DateTime? lmpDate;
                if (data != null && data['lmpDate'] != null) {
                  final rawLmp = data['lmpDate'];
                  if (rawLmp is Timestamp) {
                    lmpDate = rawLmp.toDate();
                  }
                }

                if (lmpDate == null) {
                  return _buildSetupView(context);
                }

                final calculation = PregnancyCalculator.calculate(lmpDate);
                final safeWeek = calculation.week.clamp(1, PregnancyData.weeks.length);
                final weekData = PregnancyData.weeks[safeWeek - 1];

                return CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      expandedHeight: 120.0,
                      floating: false,
                      pinned: true,
                      flexibleSpace: FlexibleSpaceBar(
                        title: Text(
                          'Shtatzania Ime',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        centerTitle: false,
                        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                      ),
                      actions: [
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined),
                          onPressed: () => Navigator.pushNamed(context, '/reminders'),
                        ),
                        IconButton(
                          icon: const Icon(Icons.favorite_border),
                          onPressed: () => Navigator.pushNamed(context, '/favorites'),
                        ),
                      ],
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCurrentWeekCard(context, calculation, weekData),
                            const SizedBox(height: 24),
                            _buildSectionTitle(context, 'Veprime të Shpejta'),
                            const SizedBox(height: 16),
                            _buildQuickActions(context),
                            const SizedBox(height: 24),

                            // Për test hiqe reklamën përkohësisht
                            // const BannerAdWidget(),
                            // const SizedBox(height: 24),

                            _buildSectionTitle(context, 'Zhvillimi i Bebes'),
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
      ),
    );
  }

  Widget _buildSetupView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            const Text(
              'Mirësevini në udhëtimin tuaj!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Për të ndjekur shtatzaninë tuaj, ju lutem vendosni datën e fundit të menstruacioneve.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/calculator'),
              child: const Text('Vendos datën e LMP'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentWeekCard(
      BuildContext context,
      PregnancyResult calc,
      WeekData data,
      ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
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
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Dita ${calc.day}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 20),
          LinearProgressIndicator(
            value: calc.week / 40,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            borderRadius: BorderRadius.circular(10),
            minHeight: 8,
          ),
          const SizedBox(height: 12),
          Text(
            'Data e pritshme: ${calc.dueDate.day}/${calc.dueDate.month}/${calc.dueDate.year}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildActionItem(context, 'Kamera', Colors.indigo,
                () => Navigator.pushNamed(context, '/photos')),
        _buildActionItem(context, 'Pesha', Colors.blue,
                () => Navigator.pushNamed(context, '/weight')),
        _buildActionItem(context, 'Glukoza', Colors.orange,
                () => Navigator.pushNamed(context, '/glucose')),
        _buildActionItem(context, 'Tensioni', Colors.redAccent,
                () => Navigator.pushNamed(context, '/bp')),
        _buildActionItem(context, 'Kujtesa', Colors.teal,
                () => Navigator.pushNamed(context, '/reminders')),
        _buildActionItem(context, 'Kalkulator', Colors.purple,
                () => Navigator.pushNamed(context, '/calculator')),
        _buildActionItem(context, 'Shkelmimet e bebit', Colors.green,
                () => Navigator.pushNamed(context, '/kick-counter')),
        _buildActionItem(context, 'Ovulimi', Colors.pinkAccent,
                () => Navigator.pushNamed(context, '/ovulation')),
      ],
    );
  }

  Widget _buildActionItem(
      BuildContext context,
      String label,
      Color color,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Center(
              child: Image.asset(
                'assets/icon/3d/${_getIconName(label)}.png',
                width: 72,
                height: 72,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.image_not_supported,
                    size: 40,
                    color: color.withOpacity(0.5),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getIconName(String label) {
    switch (label) {
      case 'Kamera':
        return 'camera';
      case 'Pesha':
        return 'weight';
      case 'Glukoza':
        return 'glucose';
      case 'Tensioni':
        return 'blood_pressure';
      case 'Kujtesa':
        return 'reminder';
      case 'Kalkulator':
        return 'calculator_pregnancy';
      case 'Shkelmimet e bebit':
        return 'kick_counter';
      case 'Ovulimi':
        return 'ovulation';
      default:
        return 'app_icon';
    }
  }

  Widget _buildBabyGrowthCard(BuildContext context, WeekData data) {
    final int displayWeek = data.week.clamp(1, 40);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WeekDetailScreen(weekData: data),
            ),
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: Image.asset(
                  'assets/fruits/week_$displayWeek.png',
                  width: 85,
                  height: 85,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.image_not_supported,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Bebja është sa një ${babySizeNames[displayWeek] ?? ""}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6E5560),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Pesha: ~${data.babyWeight}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Gjatësia: ~${data.babyLength}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Lexo më shumë →',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
