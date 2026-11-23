import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/nutrition_controller.dart';
import '../../domain/entities/recipe.dart';

class AIRecpeGeneratorScreen extends StatefulWidget {
  const AIRecpeGeneratorScreen({super.key});

  @override
  State<AIRecpeGeneratorScreen> createState() => _AIRecpeGeneratorScreenState();
}

class _AIRecpeGeneratorScreenState extends State<AIRecpeGeneratorScreen> {
  final _ingredientsController = TextEditingController();
  Recipe? _generatedRecipe;

  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kSuccess = Color(0xFF4CAF50);
  static const kCardRadius = 28.0;

  void _generate() async {
    if (_ingredientsController.text.isEmpty) return;

    final ingredients = _ingredientsController.text.split(',').map((e) => e.trim()).toList();
    final locale = Localizations.localeOf(context).languageCode;
    final recipe = await context.read<NutritionController>().getRecipe(ingredients, locale);

    setState(() {
      _generatedRecipe = recipe;
    });

    if (recipe != null) {
      AdService().showInterstitialAd();
    }
  }

  @override
  void dispose() {
    _ingredientsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          title: Text(
            l10n.aiRecipes,
            style: const TextStyle(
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
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(l10n),
                  const SizedBox(height: 32),
                  _buildInputSection(controller.isLoading, l10n),
                  if (_generatedRecipe != null && !controller.isLoading) ...[
                    const SizedBox(height: 40),
                    _buildRecipeCard(_generatedRecipe!, l10n),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.cookWithWhatYouHave,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.recipeGeneratorDesc,
          style: TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildInputSection(bool isLoading, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: _ingredientsController,
            maxLines: 3,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kTextDark),
            decoration: InputDecoration(
              hintText: l10n.ingredientsHint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: kBackground,
              contentPadding: const EdgeInsets.all(20),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: isLoading ? null : _generate,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor: kWhite,
                elevation: 8,
                shadowColor: kPrimary.withOpacity(0.3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              ),
              child: isLoading
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: kWhite, strokeWidth: 3))
                : Text(
                    l10n.generateRecipeCaps,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeCard(Recipe recipe, AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 25, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Icon
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: kPrimary.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.restaurant_menu_rounded, color: kPrimary, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        recipe.title,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _buildRecipeBadge(Icons.timer_outlined, recipe.preparationTime.isNotEmpty ? recipe.preparationTime : l10n.timePlaceholder),
                    const SizedBox(width: 12),
                    _buildRecipeBadge(Icons.verified_user_rounded, l10n.safeLabel, color: kSuccess),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSubTitle(l10n.ingredientsCaps),
                const SizedBox(height: 16),
                ...recipe.ingredients.map((item) => _buildCheckItem(item)),

                const SizedBox(height: 32),
                _buildSubTitle(l10n.preparationCaps),
                const SizedBox(height: 16),
                ...recipe.steps.asMap().entries.map((entry) => _buildStepItem(entry.key + 1, entry.value)),

                if (recipe.nutritionBenefits != null && recipe.nutritionBenefits!.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  _buildSubTitle(l10n.benefitsCaps),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: kBackground,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: kPrimary.withOpacity(0.1), width: 1),
                    ),
                    child: Text(
                      recipe.nutritionBenefits!,
                      style: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF424242), fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeBadge(IconData icon, String text, {Color? color}) {
    final displayColor = color ?? kTextGrey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: displayColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: displayColor),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(color: displayColor, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSubTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        color: kPrimary,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildCheckItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
            child: Icon(Icons.check_circle_rounded, size: 16, color: kPrimary.withOpacity(0.4)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF424242)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: kPrimary, shape: BoxShape.circle),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(color: kWhite, fontWeight: FontWeight.w900, fontSize: 13),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, height: 1.5, fontWeight: FontWeight.w600, color: Color(0xFF424242)),
            ),
          ),
        ],
      ),
    );
  }
}
