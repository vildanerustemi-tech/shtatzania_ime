import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/nutrition_controller.dart';
import '../../domain/entities/nutrition_entry.dart';

class WaterTrackerScreen extends StatefulWidget {
  const WaterTrackerScreen({super.key});

  @override
  State<WaterTrackerScreen> createState() => _WaterTrackerScreenState();
}

class _WaterTrackerScreenState extends State<WaterTrackerScreen> {
  double _currentIntake = 0.0;
  final double _goal = 2.5; // Default goal for pregnant women

  @override
  void initState() {
    super.initState();
    _loadTodayIntake();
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
    });
  }

  void _addWater(double amount) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final entry = NutritionEntry(
      id: '',
      userId: userId,
      mealType: 'Ujë',
      foodItems: [],
      notes: 'Shtuar ${amount}L ujë',
      waterIntake: amount,
      createdAt: DateTime.now(),
      pregnancyWeek: context.read<NutritionController>().profile?.pregnancyWeek,
    );

    await context.read<NutritionController>().addEntry(entry);
    setState(() {
      _currentIntake += amount;
    });
  }

  @override
  Widget build(BuildContext context) {
    double progress = (_currentIntake / _goal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Gjurmuesi i Ujit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildProgressCard(progress),
            const SizedBox(height: 40),
            _buildQuickAdd(),
            const SizedBox(height: 48),
            _buildTipsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(double progress) {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 15,
                  backgroundColor: Colors.blue.shade50,
                  color: Colors.blue,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                children: [
                  const Icon(Icons.water_drop_rounded, color: Colors.blue, size: 40),
                  const SizedBox(height: 8),
                  Text(
                    '${_currentIntake.toStringAsFixed(1)} L',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    'nga ${_goal} L',
                    style: TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            progress >= 1.0 ? 'Urime! Keni arritur objektivin.' : 'Vazhdoni kështu! Hidratimi është kyç.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAdd() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Shto shpejt', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildAddButton(0.25, '250ml'),
            _buildAddButton(0.5, '500ml'),
            _buildAddButton(0.75, '750ml'),
          ],
        ),
      ],
    );
  }

  Widget _buildAddButton(double amount, String label) {
    return GestureDetector(
      onTap: () => _addWater(amount),
      child: PremiumCard(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            const Icon(Icons.local_drink_rounded, color: Colors.blue),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: Colors.blue),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Gjatë shtatzënisë rekomandohet të pini të paktën 8-10 gota ujë në ditë.',
              style: TextStyle(fontSize: 13, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }
}
