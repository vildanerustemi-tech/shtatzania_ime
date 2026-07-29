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
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kSuccess = Color(0xFF4CAF50);
  static const kCardRadius = 28.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NutritionController>().generateDailyPlan('sq');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          primary: kPrimary,
          surface: kWhite,
          background: kBackground,
        ),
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
          title: const Text(
            'Plani im i sotëm',
            style: TextStyle(
              color: kTextDark,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: -1.0,
            ),
          ),
          centerTitle: false,
        ),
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
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryCard(plan.dailyPlan),
                  const SizedBox(height: 40),
                  const Text(
                    'Sugjerimet për Vaktet',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 20),
                  ...plan.meals.map((meal) => _buildMealCard(meal)),
                  const SizedBox(height: 12),
                  _buildListSection('Snacks të Shëndetshëm', plan.snacks, Icons.apple_rounded, Colors.orange),
                  const SizedBox(height: 32),
                  _buildListSection('Këshilla për Hidratim', plan.hydrationTips, Icons.water_drop_rounded, Colors.blue),
                  const SizedBox(height: 48),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String summary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.06), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: kPrimary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.auto_awesome_rounded, color: kPrimary, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'UDHËZIMI I AI',
                style: TextStyle(fontWeight: FontWeight.w900, color: kPrimary, fontSize: 12, letterSpacing: 1.2),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            summary,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.6,
              color: Color(0xFF424242),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealCard(MealSuggestion meal) {
    IconData mealIcon;
    Color mealColor;
    
    switch (meal.type.toLowerCase()) {
      case 'mëngjesi':
        mealIcon = Icons.wb_sunny_rounded;
        mealColor = const Color(0xFFFBC02D);
        break;
      case 'dreka':
        mealIcon = Icons.lunch_dining_rounded;
        mealColor = const Color(0xFF42A5F5);
        break;
      case 'darka':
        mealIcon = Icons.dark_mode_rounded;
        mealColor = const Color(0xFF7E57C2);
        break;
      default:
        mealIcon = Icons.restaurant_rounded;
        mealColor = kPrimary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: mealColor.withOpacity(0.1), shape: BoxShape.circle),
                      child: Icon(mealIcon, size: 18, color: mealColor),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      meal.type.toUpperCase(),
                      style: TextStyle(fontWeight: FontWeight.w900, color: mealColor, fontSize: 12, letterSpacing: 1.2),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  meal.name,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                ),
                const SizedBox(height: 8),
                Text(
                  meal.description,
                  style: TextStyle(fontSize: 14, color: kTextGrey, height: 1.5, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: meal.ingredients.map((i) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: kBackground,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: Colors.black.withOpacity(0.05), width: 1),
                    ),
                    child: Text(
                      i,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kTextDark),
                    ),
                  )).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListSection(String title, List<String> items, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(kCardRadius),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5)),
            ],
          ),
          child: Column(
            children: items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                    child: Icon(Icons.check_rounded, size: 10, color: color),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF424242), height: 1.5),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: kPrimary),
          const SizedBox(height: 32),
          const Text(
            'AI po përgatit planin tënd...',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Personalizimi sipas nevojave tuaja',
            style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w600, fontSize: 15),
          ),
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
            Icon(Icons.error_outline_rounded, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 24),
            Text(
              error ?? 'Ndodhi një gabim gjatë gjenerimit.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: kTextDark),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => context.read<NutritionController>().generateDailyPlan('sq'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimary,
                  foregroundColor: kWhite,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text('PROVO PËRSËRI', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
