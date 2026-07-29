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
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kCardRadius = 28.0;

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
        body: Consumer<NutritionController>(
          builder: (context, controller, child) {
            if (controller.isLoading && controller.profile == null) {
              return const Center(child: CircularProgressIndicator(color: kPrimary));
            }

            if (controller.profile == null) {
              return _buildSetupPrompt();
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildWelcomeHeader(),
                      const SizedBox(height: 32),
                      _buildMainHeroCard(),
                      const SizedBox(height: 40),
                      _buildSectionHeader('Veglat Nutricionale'),
                      const SizedBox(height: 20),
                      _buildToolsGrid(),
                      const SizedBox(height: 40),
                      _buildSectionHeader('Edukim & Këshilla'),
                      const SizedBox(height: 20),
                      _buildGuideCard(),
                      const SizedBox(height: 40),
                      _buildHealthDisclaimer(),
                      const SizedBox(height: 60),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      backgroundColor: kBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      title: const Text(
        'AI Kitchen',
        style: TextStyle(
          color: kTextDark,
          fontWeight: FontWeight.w900,
          fontSize: 28,
          letterSpacing: -1.0,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Hero(
            tag: 'profile_btn',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NutritionProfileSetupScreen()),
                ),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: kWhite,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: kPrimary.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.tune_rounded, color: kPrimary, size: 24),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mirë se erdhe',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: kPrimary.withOpacity(0.8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Kujdesi për veten fillon këtu',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: kTextDark,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildMainHeroCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kCardRadius),
        gradient: const LinearGradient(
          colors: [kPrimary, Color(0xFFFF85B3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: kPrimary.withOpacity(0.3),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DailyPlanScreen())),
          borderRadius: BorderRadius.circular(kCardRadius),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: kWhite.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: const Text(
                          'E RE',
                          style: TextStyle(color: kWhite, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Plani im i sotëm',
                        style: TextStyle(color: kWhite, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'AI gjeneron menunë perfekte për fazën tuaj të shtatzënisë.',
                        style: TextStyle(color: kWhite.withOpacity(0.9), fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: kWhite,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: kPrimary, size: 32),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
      ],
    );
  }

  Widget _buildToolsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 20,
      crossAxisSpacing: 20,
      childAspectRatio: 0.95,
      children: [
        _buildPremiumToolCard(
          'Skano Ushqimin',
          'Analizë AI',
          Icons.qr_code_scanner_rounded,
          const Color(0xFF5C6BC0),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodScannerScreen())),
        ),
        _buildPremiumToolCard(
          'Receta AI',
          'Gatuaj shëndetshëm',
          Icons.restaurant_menu_rounded,
          const Color(0xFFFFA726),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AIRecpeGeneratorScreen())),
        ),
        _buildPremiumToolCard(
          'Ditari',
          'Historia ime',
          Icons.auto_stories_rounded,
          const Color(0xFF66BB6A),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodDiaryScreen())),
        ),
        _buildPremiumToolCard(
          'Hidratimi',
          'Gjurmo ujin',
          Icons.water_drop_rounded,
          const Color(0xFF26C6DA),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WaterTrackerScreen())),
        ),
      ],
    );
  }

  Widget _buildPremiumToolCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(kCardRadius),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: kTextDark, letterSpacing: -0.3),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: kTextGrey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGuideCard() {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NutritionGuideScreen())),
          borderRadius: BorderRadius.circular(kCardRadius),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: kPrimary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.menu_book_rounded, color: kPrimary, size: 30),
                ),
                const SizedBox(width: 20),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Udhëzuesi Nutricional',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Këshilla profesionale për çdo javë',
                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: kTextGrey),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: kTextGrey, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHealthDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: Color(0xFF1976D2), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'UDHËZIM EDUKATIV',
                  style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1976D2), fontSize: 12, letterSpacing: 1),
                ),
                const SizedBox(height: 8),
                Text(
                  'Këshillat e AI janë vetëm për qëllime edukative. Konsultohuni me mjekun tuaj për çdo ndryshim në dietë.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: Colors.blue.shade900, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupPrompt() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(color: kBackground),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: kWhite,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: kPrimary.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10)),
                  ],
                ),
                child: const Icon(Icons.restaurant_rounded, size: 60, color: kPrimary),
              ),
              const SizedBox(height: 40),
              const Text(
                'Personalizoni ushqimin',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Plotësoni profilin tuaj nutricional për të marrë këshilla të personalizuara nga AI ynë inteligjent.',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextGrey, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NutritionProfileSetupScreen()),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary,
                    foregroundColor: kWhite,
                    elevation: 10,
                    shadowColor: kPrimary.withOpacity(0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  ),
                  child: const Text(
                    'FILLONI TANI',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
