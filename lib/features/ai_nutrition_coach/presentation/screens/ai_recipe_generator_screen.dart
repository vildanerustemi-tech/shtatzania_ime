import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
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

  void _generate() async {
    if (_ingredientsController.text.isEmpty) return;
    
    final ingredients = _ingredientsController.text.split(',').map((e) => e.trim()).toList();
    final recipe = await context.read<NutritionController>().getRecipe(ingredients, 'sq');
    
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Receta AI', style: TextStyle(fontWeight: FontWeight.w900)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<NutritionController>(
        builder: (context, controller, child) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Çfarë keni në frigorifer?',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  'Shkruani përbërësit dhe inteligjenca artificiale do të krijojë një recetë të shëndetshme posaçërisht për ju.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 15, height: 1.4),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _ingredientsController,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: 'psh. Vezë, spinaq, djathë, domate...',
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: const EdgeInsets.all(20),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: controller.isLoading ? null : _generate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BabyTheme.primary,
                    minimumSize: const Size(double.infinity, 64),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 0,
                  ),
                  child: controller.isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'GJENERO RECETËN', 
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)
                      ),
                ),
                if (_generatedRecipe != null) ...[
                  const SizedBox(height: 40),
                  _buildRecipeDetails(_generatedRecipe!),
                ],
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildRecipeDetails(Recipe recipe) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, color: BabyTheme.primary, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                recipe.title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.black87),
              ),
            ),
          ],
        ),
        if (recipe.preparationTime.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.timer_outlined, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Text(
                recipe.preparationTime,
                style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ],
          ),
        ],
        const SizedBox(height: 32),
        _buildSectionTitle('Përbërësit'),
        const SizedBox(height: 16),
        ...recipe.ingredients.map((item) => _buildListItem(item, isBullet: true)),
        const SizedBox(height: 32),
        _buildSectionTitle('Mënyra e Përgatitjes'),
        const SizedBox(height: 16),
        ...recipe.steps.asMap().entries.map((entry) => _buildListItem(entry.value, index: entry.key + 1)),
        if (recipe.nutritionBenefits != null && recipe.nutritionBenefits!.isNotEmpty) ...[
          const SizedBox(height: 32),
          _buildSectionTitle('Vlerat Ushqyese'),
          const SizedBox(height: 16),
          GlassCard(
            padding: const EdgeInsets.all(20),
            borderRadius: 20,
            child: Text(
              recipe.nutritionBenefits!,
              style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w900,
        color: BabyTheme.primary,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildListItem(String text, {bool isBullet = false, int? index}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: index != null ? 24 : 8,
            child: index != null
                ? Text('$index.', style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary))
                : const Icon(Icons.circle, size: 6, color: BabyTheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(
              text,
              style: const TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
