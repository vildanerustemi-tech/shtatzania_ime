import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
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
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kCardRadius = 28.0;

  final _foodController = TextEditingController();
  String _selectedMeal = 'Lunch';
  final List<String> _meals = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<NutritionController>().init(userId);
    }
  }

  String _getMealLabel(String meal, AppLocalizations l10n) {
    switch (meal.toLowerCase()) {
      case 'breakfast':
      case 'mëngjesi':
        return l10n.breakfast;
      case 'lunch':
      case 'dreka':
        return l10n.lunch;
      case 'dinner':
      case 'darka':
        return l10n.dinner;
      case 'snack':
        return l10n.snack;
      case 'water':
      case 'ujë':
        return l10n.water;
      default:
        return meal;
    }
  }

  void _showAddEntrySheet() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(kCardRadius)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  l10n.newEntry,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                ),
                const SizedBox(height: 28),
                _buildSheetLabel(l10n.mealTypeLabel),
                const SizedBox(height: 12),
                Row(
                  children: _meals.map((m) => Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(() => _selectedMeal = m),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _selectedMeal == m ? kPrimary : kBackground,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: _selectedMeal == m ? [
                            BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
                          ] : null,
                        ),
                        child: Center(
                          child: Text(
                            _getMealLabel(m, l10n),
                            style: TextStyle(
                              color: _selectedMeal == m ? kWhite : kTextDark.withOpacity(0.7),
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 32),
                _buildSheetLabel(l10n.foodDescriptionLabel),
                const SizedBox(height: 12),
                TextField(
                  controller: _foodController,
                  maxLines: 3,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: kTextDark),
                  decoration: InputDecoration(
                    hintText: l10n.foodDescriptionHint,
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
                    filled: true,
                    fillColor: kBackground,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.all(20),
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton(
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
                      backgroundColor: kPrimary,
                      foregroundColor: kWhite,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      elevation: 8,
                      shadowColor: kPrimary.withOpacity(0.3),
                    ),
                    child: Text(l10n.saveToDiary, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSheetLabel(String label) {
    return Text(
      label,
      style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          title: Text(
            l10n.foodDiaryTitle,
            style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -1.0),
          ),
          centerTitle: false,
        ),
        body: Consumer<NutritionController>(
          builder: (context, controller, child) {
            if (controller.entries.isEmpty) {
              return _buildEmptyState(l10n);
            }

            // Group entries by date
            Map<String, List<NutritionEntry>> grouped = {};
            for (var entry in controller.entries) {
              String dateKey = DateFormat('dd MMMM, yyyy', l10n.localeName).format(entry.createdAt);
              if (!grouped.containsKey(dateKey)) grouped[dateKey] = [];
              grouped[dateKey]!.add(entry);
            }

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: grouped.keys.length,
              itemBuilder: (context, index) {
                String dateKey = grouped.keys.elementAt(index);
                List<NutritionEntry> entries = grouped[dateKey]!;
                return _buildDateGroup(dateKey, entries, l10n);
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddEntrySheet,
          backgroundColor: kPrimary,
          elevation: 10,
          label: Text(l10n.registerBtn, style: const TextStyle(fontWeight: FontWeight.w900, color: kWhite, letterSpacing: 1)),
          icon: const Icon(Icons.add_rounded, color: kWhite, size: 28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        ),
      ),
    );
  }

  Widget _buildDateGroup(String date, List<NutritionEntry> entries, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, top: 24, bottom: 16),
          child: Text(
            date.toUpperCase(),
            style: TextStyle(color: kTextDark.withOpacity(0.5), fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.2),
          ),
        ),
        ...entries.map((e) => _buildEntryCard(e, l10n)),
      ],
    );
  }

  Widget _buildEntryCard(NutritionEntry entry, AppLocalizations l10n) {
    IconData icon;
    Color color;
    final mealType = entry.mealType.toLowerCase();

    if (mealType.contains('mëngjesi') || mealType == 'breakfast') {
      icon = Icons.wb_sunny_rounded;
      color = const Color(0xFFFBC02D);
    } else if (mealType.contains('dreka') || mealType == 'lunch') {
      icon = Icons.lunch_dining_rounded;
      color = const Color(0xFF42A5F5);
    } else if (mealType.contains('darka') || mealType == 'dinner') {
      icon = Icons.dark_mode_rounded;
      color = const Color(0xFF7E57C2);
    } else if (mealType.contains('ujë') || mealType == 'water') {
      icon = Icons.water_drop_rounded;
      color = const Color(0xFF26C6DA);
    } else {
      icon = Icons.apple_rounded;
      color = kPrimary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getMealLabel(entry.mealType, l10n).toUpperCase(),
                      style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 11, letterSpacing: 1),
                    ),
                    Text(
                      DateFormat('HH:mm').format(entry.createdAt),
                      style: TextStyle(color: kTextGrey, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  entry.waterIntake != null ? '${entry.waterIntake}L ${l10n.water}' : entry.foodItems.join(', '),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kTextDark, letterSpacing: -0.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: kWhite, shape: BoxShape.circle, boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.05), blurRadius: 20)]),
              child: const Icon(Icons.menu_book_rounded, size: 64, color: Color(0xFFF8DCE8)),
            ),
            const SizedBox(height: 32),
            Text(
              l10n.foodDiaryEmptyTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.foodDiaryEmptySubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
