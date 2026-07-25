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
      restrictions: [], // Can add more fields if needed
      pregnancyWeek: 24, // In real app, get from Global Pregnancy State
    );

    await context.read<NutritionController>().saveProfile(profile);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profili Nutricional')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Të dhënat fizike', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _heightController,
                      decoration: const InputDecoration(labelText: 'Gjatësia (cm)', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      decoration: const InputDecoration(labelText: 'Pesha (kg)', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Niveli i aktivitetit', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildActivitySelector(),
              const SizedBox(height: 24),
              const Text('Preferencat ushqimore', style: TextStyle(fontWeight: FontWeight.bold)),
              _buildChipGroup(_prefOptions, _selectedPreferences),
              const SizedBox(height: 24),
              const Text('Alergjitë', style: TextStyle(fontWeight: FontWeight.bold)),
              _buildChipGroup(_allergyOptions, _selectedAllergies),
              const SizedBox(height: 40),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivitySelector() {
    return Wrap(
      spacing: 8,
      children: _activities.map((a) {
        bool isSelected = _activityLevel == a;
        return ChoiceChip(
          label: Text(a.toUpperCase()),
          selected: isSelected,
          onSelected: (val) => setState(() => _activityLevel = a),
          selectedColor: BabyTheme.primary.withOpacity(0.2),
        );
      }).toList(),
    );
  }

  Widget _buildChipGroup(List<String> options, List<String> selected) {
    return Wrap(
      spacing: 8,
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
        );
      }).toList(),
    );
  }

  Widget _buildSaveButton() {
    return Consumer<NutritionController>(
      builder: (context, controller, child) {
        return ElevatedButton(
          onPressed: controller.isLoading ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: BabyTheme.primary,
            minimumSize: const Size(double.infinity, 60),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: controller.isLoading 
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text('RUAJ PROFILIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        );
      },
    );
  }
}
