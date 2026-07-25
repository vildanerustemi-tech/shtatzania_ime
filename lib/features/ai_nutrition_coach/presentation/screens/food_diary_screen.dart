import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/nutrition_controller.dart';
import '../../domain/entities/nutrition_entry.dart';

class FoodDiaryScreen extends StatefulWidget {
  const FoodDiaryScreen({super.key});

  @override
  State<FoodDiaryScreen> createState() => _FoodDiaryScreenState();
}

class _FoodDiaryScreenState extends State<FoodDiaryScreen> {
  final _foodController = TextEditingController();
  String _selectedMeal = 'Dreka';
  final List<String> _meals = ['Mëngjesi', 'Dreka', 'Darka', 'Snack'];

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<NutritionController>().init(userId);
    }
  }

  void _showAddEntrySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => GlassCard(
          borderRadius: 32,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 32,
            left: 24,
            right: 24,
            top: 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              const Text('Shëno Ushqimin', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                value: _selectedMeal,
                items: _meals.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                onChanged: (val) => setModalState(() => _selectedMeal = val!),
                decoration: const InputDecoration(labelText: 'Vakti', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _foodController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Çfarë hëngre?',
                  hintText: 'psh. Sallatë me pulë, mollë...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (_foodController.text.isNotEmpty) {
                    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
                    final entry = NutritionEntry(
                      id: '',
                      userId: userId,
                      mealType: _selectedMeal,
                      foodItems: _foodController.text.split(',').map((e) => e.trim()).toList(),
                      notes: '',
                      createdAt: DateTime.now(),
                      pregnancyWeek: context.read<NutritionController>().profile?.pregnancyWeek,
                    );
                    await context.read<NutritionController>().addEntry(entry);
                    _foodController.clear();
                    if (mounted) Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyTheme.primary,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('RUAJ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ditari Ushqimor')),
      body: Consumer<NutritionController>(
        builder: (context, controller, child) {
          if (controller.entries.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: controller.entries.length,
            itemBuilder: (context, index) {
              final entry = controller.entries[index];
              return _buildEntryCard(entry);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEntrySheet,
        backgroundColor: BabyTheme.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 24),
          const Text('Ditari juaj është bosh', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Filloni të regjistroni ushqimet e ditës.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildEntryCard(NutritionEntry entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.mealType.toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary, fontSize: 11),
                ),
                Text(
                  DateFormat('HH:mm').format(entry.createdAt),
                  style: TextStyle(color: BabyTheme.textSecondary, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              entry.foodItems.join(', '),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
