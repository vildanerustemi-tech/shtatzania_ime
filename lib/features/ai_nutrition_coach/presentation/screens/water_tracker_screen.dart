import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/nutrition_controller.dart';
import '../../domain/entities/nutrition_entry.dart';

class WaterTrackerScreen extends StatefulWidget {
  const WaterTrackerScreen({super.key});

  @override
  State<WaterTrackerScreen> createState() => _WaterTrackerScreenState();
}

class _WaterTrackerScreenState extends State<WaterTrackerScreen> with SingleTickerProviderStateMixin {
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kWaterBlue = Color(0xFF4FC3F7);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kCardRadius = 32.0;

  double _currentIntake = 0.0;
  final double _goal = 2.5;
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _progressAnimation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _loadTodayIntake();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _loadTodayIntake() {
    final entries = context.read<NutritionController>().entries;
    final today = DateTime.now();
    double total = 0;
    for (var entry in entries) {
      if (entry.createdAt.year == today.year &&
          entry.createdAt.month == today.month &&
          entry.createdAt.day == today.day &&
          entry.waterIntake != null) {
        total += entry.waterIntake!;
      }
    }
    setState(() {
      _currentIntake = total;
      _progressAnimation = Tween<double>(begin: 0, end: (_currentIntake / _goal).clamp(0.0, 1.0)).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
      );
    });
    _animationController.forward(from: 0);
  }

  void _addWater(double amount) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final entry = NutritionEntry(
      id: '',
      userId: userId,
      mealType: 'Water',
      foodItems: [],
      notes: 'Added ${amount}L water',
      waterIntake: amount,
      createdAt: DateTime.now(),
      pregnancyWeek: context.read<NutritionController>().profile?.pregnancyWeek,
    );

    await context.read<NutritionController>().addEntry(entry);

    setState(() {
      double oldIntake = _currentIntake;
      _currentIntake += amount;
      _progressAnimation = Tween<double>(
        begin: (oldIntake / _goal).clamp(0.0, 1.0),
        end: (_currentIntake / _goal).clamp(0.0, 1.0)
      ).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
      );
    });
    _animationController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kWaterBlue),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            l10n.waterTrackerTitle,
            style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -1.0),
          ),
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Column(
            children: [
              _buildProgressCard(l10n),
              const SizedBox(height: 32),
              _buildQuickAddSection(l10n),
              const SizedBox(height: 32),
              _buildHistorySection(l10n),
              const SizedBox(height: 32),
              _buildEducationCard(l10n),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressCard(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kWaterBlue.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 15)),
        ],
      ),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: _progressAnimation.value,
                      strokeWidth: 14,
                      backgroundColor: kWaterBlue.withOpacity(0.1),
                      color: kWaterBlue,
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.water_drop_rounded, color: kWaterBlue.withOpacity(0.5), size: 32),
                      const SizedBox(height: 8),
                      Text(
                        '${_currentIntake.toStringAsFixed(1)}',
                        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -2, color: kTextDark),
                      ),
                      Text(
                        l10n.litersToday,
                        style: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: kWaterBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.flag_rounded, color: kWaterBlue, size: 18),
                const SizedBox(width: 8),
                Text(
                  l10n.waterGoal(_goal.toStringAsFixed(1)),
                  style: const TextStyle(color: kWaterBlue, fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.addConsumption,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildAddButton(0.25, '250ml', '🥤'),
            const SizedBox(width: 16),
            _buildAddButton(0.5, '500ml', '🥛'),
            const SizedBox(width: 16),
            _buildAddButton(0.75, '750ml', '🍾'),
          ],
        ),
      ],
    );
  }

  Widget _buildAddButton(double amount, String label, String emoji) {
    return Expanded(
      child: Material(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () => _addWater(amount),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.black.withOpacity(0.03), width: 1),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(height: 8),
                Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: kTextDark)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistorySection(AppLocalizations l10n) {
    final todayEntries = context.read<NutritionController>().entries.where((e) {
      final today = DateTime.now();
      return e.createdAt.year == today.year && e.createdAt.month == today.month && e.createdAt.day == today.day && e.waterIntake != null;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.todayHistory,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
            ],
          ),
          child: todayEntries.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(32),
                child: Center(child: Text(l10n.noEntriesToday, style: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w600))),
              )
            : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                itemCount: todayEntries.length,
                separatorBuilder: (_, __) => const Divider(height: 24, indent: 48),
                itemBuilder: (context, index) {
                  final e = todayEntries.reversed.toList()[index];
                  return Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: kWaterBlue.withOpacity(0.1), shape: BoxShape.circle),
                        child: const Icon(Icons.water_drop_rounded, color: kWaterBlue, size: 18),
                      ),
                      const SizedBox(width: 16),
                      Text('${e.waterIntake}L ${l10n.water}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: kTextDark)),
                      const Spacer(),
                      Text(
                        '${e.createdAt.hour}:${e.createdAt.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                    ],
                  );
                },
              ),
        ),
      ],
    );
  }

  Widget _buildEducationCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [kWaterBlue.withOpacity(0.8), kWaterBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kWaterBlue.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.tips_and_updates_rounded, color: kWhite, size: 32),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.whyHydrationImportant,
                  style: const TextStyle(color: kWhite, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: -0.3),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.hydrationImportanceDesc,
                  style: const TextStyle(color: kWhite, fontSize: 12, fontWeight: FontWeight.w500, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
