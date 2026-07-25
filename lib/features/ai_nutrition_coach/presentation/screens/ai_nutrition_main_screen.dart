import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/nutrition_controller.dart';
import 'nutrition_profile_setup_screen.dart';
import 'daily_plan_screen.dart';
import 'food_diary_screen.dart';
import 'ai_recipe_generator_screen.dart';
import 'food_scanner_screen.dart';
import 'water_tracker_screen.dart';
import 'nutrition_guide_screen.dart';

class AINutritionMainScreen extends StatefulWidget {
  const AINutritionMainScreen({super.key});

  @override
  State<AINutritionMainScreen> createState() => _AINutritionMainScreenState();
}

class _AINutritionMainScreenState extends State<AINutritionMainScreen> {
  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<NutritionController>().init(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuzhina AI'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NutritionProfileSetupScreen()),
            ),
            icon: const Icon(Icons.person_outline_rounded),
            tooltip: 'Profili Nutricional',
          ),
        ],
      ),
      body: Consumer<NutritionController>(
        builder: (context, controller, child) {
          if (controller.isLoading && controller.profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.profile == null) {
            return _buildSetupPrompt();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeHeader(),
                const SizedBox(height: 32),
                _buildMainActions(),
                const SizedBox(height: 32),
                _buildSectionTitle('Veglat Nutricionale'),
                const SizedBox(height: 16),
                _buildToolsGrid(),
                const SizedBox(height: 32),
                _buildSectionTitle('Edukim & Këshilla'),
                const SizedBox(height: 16),
                _buildEducationCard(),
                const SizedBox(height: 48),
                _buildDisclaimer(),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildSetupPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.restaurant_menu_rounded, size: 80, color: Colors.grey),
            const SizedBox(height: 24),
            const Text(
              'Personalizoni ushqimin tuaj',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Plotësoni profilin tuaj nutricional për të marrë këshilla të personalizuara nga AI.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NutritionProfileSetupScreen()),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BabyTheme.primary,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('FILLONI TANI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mirë se erdhe në Kuzhinën AI',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: BabyTheme.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          'Ushqim i shëndetshëm për ty dhe bebin tënd.',
          style: TextStyle(fontSize: 15, color: BabyTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildMainActions() {
    return PremiumCard(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DailyPlanScreen())),
      gradient: LinearGradient(
        colors: [BabyTheme.primary, BabyTheme.primary.withOpacity(0.7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: const Row(
        children: [
          Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 40),
          SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Plani im i sotëm',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Gjenero menunë tënde me AI',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: BabyTheme.textPrimary),
    );
  }

  Widget _buildToolsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _buildToolCard('Skano Ushqimin', Icons.camera_enhance_rounded, Colors.blue, () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodScannerScreen()));
        }),
        _buildToolCard('Receta AI', Icons.outdoor_grill_rounded, Colors.orange, () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AIRecpeGeneratorScreen()));
        }),
        _buildToolCard('Ditari', Icons.menu_book_rounded, Colors.green, () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodDiaryScreen()));
        }),
        _buildToolCard('Uji', Icons.water_drop_rounded, Colors.cyan, () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const WaterTrackerScreen()));
        }),
      ],
    );
  }

  Widget _buildToolCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return PremiumCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildEducationCard() {
    return PremiumCard(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NutritionGuideScreen())),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.pink.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.menu_book_rounded, color: BabyTheme.primary),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Udhëzuesi Nutricional', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Mësoni rreth ushqimit në çdo fazë', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildDisclaimer() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Colors.blue.shade50,
      child: const Column(
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.blue),
              SizedBox(width: 12),
              Text('UDHËZIM EDUKATIV', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.blue, fontSize: 12)),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'Këshillat e AI janë vetëm për qëllime edukative dhe nuk zëvendësojnë mendimin e mjekut ose nutricionistit tuaj.',
            style: TextStyle(fontSize: 12, height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
