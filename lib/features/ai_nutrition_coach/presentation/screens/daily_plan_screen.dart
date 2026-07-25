import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/nutrition_controller.dart';
import '../../domain/entities/nutrition_plan.dart';

class DailyPlanScreen extends StatefulWidget {
  const DailyPlanScreen({super.key});

  @override
  State<DailyPlanScreen> createState() => _DailyPlanScreenState();
}

class _DailyPlanScreenState extends State<DailyPlanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NutritionController>().generateDailyPlan('sq');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plani Ushqimor AI')),
      body: Consumer<NutritionController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return _buildLoadingState();
          }

          if (controller.currentPlan == null) {
            return _buildErrorState(controller.error);
          }

          final plan = controller.currentPlan!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummary(plan.dailyPlan),
                const SizedBox(height: 32),
                ...plan.meals.map((meal) => _buildMealCard(meal)),
                const SizedBox(height: 24),
                _buildSection('Snacks', plan.snacks, Icons.apple_rounded, Colors.orange),
                const SizedBox(height: 24),
                _buildSection('Këshilla Hidratimi', plan.hydrationTips, Icons.water_drop_rounded, Colors.blue),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: BabyTheme.primary),
          const SizedBox(height: 24),
          const Text('AI po gatuan planin tënd...', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          Text('Kjo mund të zgjasë pak sekonda', style: TextStyle(color: BabyTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildErrorState(String? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 60, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(error ?? 'Ndodhi një gabim gjatë gjenerimit.', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.read<NutritionController>().generateDailyPlan('sq'),
              child: const Text('Provo Përsëri'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(String summary) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: BabyTheme.primary, size: 20),
              const SizedBox(width: 8),
              Text('PËRMBLEDHJA E DITËS', style: TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Text(summary, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildMealCard(MealSuggestion meal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: PremiumCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(meal.type.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary, fontSize: 11, letterSpacing: 1)),
                const Icon(Icons.restaurant_rounded, size: 16, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 8),
            Text(meal.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(meal.description, style: TextStyle(fontSize: 13, color: BabyTheme.textSecondary, height: 1.4)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: meal.ingredients.map((i) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                child: Text(i, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<String> items, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            children: [
              Icon(Icons.check_circle_outline_rounded, size: 16, color: color),
              const SizedBox(width: 12),
              Expanded(child: Text(item, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
            ],
          ),
        )),
      ],
    );
  }
}
