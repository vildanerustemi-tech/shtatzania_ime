import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/nutrition_profile.dart';
import '../controllers/nutrition_controller.dart';

class NutritionProfileSetupScreen extends StatefulWidget {
  const NutritionProfileSetupScreen({super.key});

  @override
  State<NutritionProfileSetupScreen> createState() => _NutritionProfileSetupScreenState();
}

class _NutritionProfileSetupScreenState extends State<NutritionProfileSetupScreen> {
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kCardRadius = 28.0;

  final _formKey = GlobalKey<FormState>();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  String _activityLevel = 'moderate';
  final List<String> _selectedPreferences = [];
  final List<String> _selectedAllergies = [];
  
  final List<String> _activities = ['sedentary', 'light', 'moderate', 'active'];
  final List<String> _prefOptions = ['Vegjetarian', 'Vegan', 'Pa Gluten', 'Pa Laktozë', 'Mesdhetare'];
  final List<String> _allergyOptions = ['Arrat', 'Vezët', 'Qumështi', 'Gruri', 'Peshku'];

  @override
  void initState() {
    super.initState();
    final profile = context.read<NutritionController>().profile;
    if (profile != null) {
      _heightController.text = profile.height?.toString() ?? '';
      _weightController.text = profile.weight?.toString() ?? '';
      _activityLevel = profile.activityLevel;
      _selectedPreferences.addAll(profile.preferences);
      _selectedAllergies.addAll(profile.allergies);
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final profile = NutritionProfile(
      userId: userId,
      height: double.tryParse(_heightController.text),
      weight: double.tryParse(_weightController.text),
      activityLevel: _activityLevel,
      preferences: _selectedPreferences,
      allergies: _selectedAllergies,
      restrictions: [],
      pregnancyWeek: 24, // Note: In a real scenario, this would come from a global state
    );

    await context.read<NutritionController>().saveProfile(profile);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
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
            'Profili Nutricional',
            style: TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -1.0),
          ),
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIntroSection(),
                const SizedBox(height: 40),
                _buildSectionLabel('TË DHËNAT FIZIKE'),
                const SizedBox(height: 16),
                _buildPhysicalStatsCard(),
                const SizedBox(height: 40),
                _buildSectionLabel('NIVELI I AKTIVITETIT'),
                const SizedBox(height: 16),
                _buildActivitySelector(),
                const SizedBox(height: 40),
                _buildSectionLabel('PREFERENCAT USHQIMORE'),
                const SizedBox(height: 16),
                _buildChipGroup(_prefOptions, _selectedPreferences, kPrimary),
                const SizedBox(height: 40),
                _buildSectionLabel('ALERGJITË'),
                const SizedBox(height: 16),
                _buildChipGroup(_allergyOptions, _selectedAllergies, Colors.red.shade400),
                const SizedBox(height: 60),
                _buildActionButtons(),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Personalizoni Planin',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 8),
        Text(
          'Na tregoni më shumë për veten në mënyrë që AI të gjenerojë këshilla specifike për ju.',
          style: TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
    );
  }

  Widget _buildPhysicalStatsCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.06), blurRadius: 25, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildInputField(
              controller: _heightController,
              label: 'Gjatësia',
              suffix: 'cm',
              icon: Icons.height_rounded,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: _buildInputField(
              controller: _weightController,
              label: 'Pesha',
              suffix: 'kg',
              icon: Icons.monitor_weight_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({required TextEditingController controller, required String label, required String suffix, required IconData icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 12),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: kTextDark),
          decoration: InputDecoration(
            suffixText: suffix,
            suffixStyle: const TextStyle(color: kTextGrey, fontWeight: FontWeight.bold),
            prefixIcon: Icon(icon, color: kPrimary.withOpacity(0.5), size: 22),
            filled: true,
            fillColor: kBackground,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          validator: (value) => value == null || value.isEmpty ? 'Obligueshme' : null,
        ),
      ],
    );
  }

  Widget _buildActivitySelector() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        children: _activities.map((a) {
          bool isSelected = _activityLevel == a;
          String title = '';
          String desc = '';
          IconData icon;
          
          switch(a) {
            case 'sedentary':
              title = 'Sedentare';
              desc = 'Pak ose aspak aktivitet';
              icon = Icons.chair_rounded;
              break;
            case 'light':
              title = 'Lehtësisht Aktive';
              desc = 'Ecje ose ushtrime 1-2 herë';
              icon = Icons.directions_walk_rounded;
              break;
            case 'moderate':
              title = 'Aktive';
              desc = 'Ushtrime 3-5 herë në javë';
              icon = Icons.fitness_center_rounded;
              break;
            case 'active':
              title = 'Shumë Aktive';
              desc = 'Aktivitet i rëndë fizik';
              icon = Icons.bolt_rounded;
              break;
            default:
              icon = Icons.star;
          }

          return GestureDetector(
            onTap: () => setState(() => _activityLevel = a),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? kPrimary.withOpacity(0.08) : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: isSelected ? kPrimary : Colors.transparent, width: 2),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? kPrimary : kBackground,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: isSelected ? kWhite : kPrimary, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: isSelected ? kPrimary : kTextDark)),
                        Text(desc, style: TextStyle(fontSize: 12, color: isSelected ? kPrimary.withOpacity(0.7) : kTextGrey, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  if (isSelected) const Icon(Icons.check_circle_rounded, color: kPrimary, size: 24),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChipGroup(List<String> options, List<String> selected, Color color) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: options.map((o) {
        bool isSelected = selected.contains(o);
        return FilterChip(
          label: Text(o),
          selected: isSelected,
          onSelected: (val) {
            setState(() {
              if (val) selected.add(o); else selected.remove(o);
            });
          },
          labelStyle: TextStyle(
            color: isSelected ? kWhite : kTextDark,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
          backgroundColor: kWhite,
          selectedColor: color,
          checkmarkColor: kWhite,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
            side: BorderSide(color: isSelected ? color : Colors.black.withOpacity(0.05), width: 1.5)
          ),
          elevation: isSelected ? 4 : 0,
          pressElevation: 0,
        );
      }).toList(),
    );
  }

  Widget _buildActionButtons() {
    return Consumer<NutritionController>(
      builder: (context, controller, child) {
        return SizedBox(
          width: double.infinity,
          height: 64,
          child: ElevatedButton(
            onPressed: controller.isLoading ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimary,
              foregroundColor: kWhite,
              elevation: 10,
              shadowColor: kPrimary.withOpacity(0.4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            ),
            child: controller.isLoading 
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: kWhite, strokeWidth: 3))
              : const Text(
                  'RUAJ PROFILIN', 
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)
                ),
          ),
        );
      },
    );
  }
}
