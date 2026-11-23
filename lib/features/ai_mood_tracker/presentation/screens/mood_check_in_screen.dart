import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/mood_entry.dart';
import '../controllers/mood_controller.dart';

class MoodCheckInScreen extends StatefulWidget {
  final int pregnancyWeek;
  const MoodCheckInScreen({super.key, required this.pregnancyWeek});

  @override
  State<MoodCheckInScreen> createState() => _MoodCheckInScreenState();
}

class _MoodCheckInScreenState extends State<MoodCheckInScreen> {
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

  MoodType _selectedMood = MoodType.happy;
  double _energy = 3.0;
  double _stress = 3.0;
  double _sleep = 3.0;
  final _notesController = TextEditingController();

  final Map<MoodType, String> _moodEmojis = {
    MoodType.happy: '😊',
    MoodType.good: '🙂',
    MoodType.neutral: '😐',
    MoodType.sad: '😔',
    MoodType.anxious: '😟',
    MoodType.overwhelmed: '😫',
  };

  String _getMoodName(BuildContext context, MoodType mood) {
    final l10n = AppLocalizations.of(context)!;
    switch (mood) {
      case MoodType.happy:
        return l10n.moodVeryGood;
      case MoodType.good:
        return l10n.moodGood;
      case MoodType.neutral:
        return l10n.moodNeutral;
      case MoodType.sad:
        return l10n.moodSad;
      case MoodType.anxious:
        return l10n.moodAnxious;
      case MoodType.overwhelmed:
        return l10n.moodOverwhelmed;
    }
  }

  void _save() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    final l10n = AppLocalizations.of(context)!;

    await context.read<MoodController>().addMood(
          userId: userId,
          mood: _selectedMood,
          energy: _energy,
          stress: _stress,
          sleep: _sleep,
          notes: _notesController.text,
          week: widget.pregnancyWeek,
          language: l10n.localeName,
        );

    if (mounted) {
      final controller = context.read<MoodController>();
      if (controller.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.errorGeneric(controller.error!)}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      } else {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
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
            icon: const Icon(Icons.close_rounded, color: kTextDark, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            l10n.moodDailyCheckInTitle,
            style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5),
          ),
          centerTitle: true,
        ),
        body: Consumer<MoodController>(
          builder: (context, controller, child) {
            if (controller.isLoading) {
              return _buildLoadingState(l10n);
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(l10n),
                  const SizedBox(height: 32),
                  _buildMoodSelector(context),
                  const SizedBox(height: 40),
                  _buildSectionLabel(l10n.moodTodayDetails),
                  const SizedBox(height: 16),
                  _buildWellnessSliders(l10n),
                  const SizedBox(height: 40),
                  _buildSectionLabel(l10n.moodAiDiary),
                  const SizedBox(height: 16),
                  _buildNotesField(l10n),
                  const SizedBox(height: 48),
                  _buildSaveButton(l10n),
                  const SizedBox(height: 60),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.moodHowAreYouFeeling,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.moodMindBodyImportance,
          style: const TextStyle(fontSize: 15, color: kTextGrey, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
    );
  }

  Widget _buildMoodSelector(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: MoodType.values.map((m) {
                bool isSelected = _selectedMood == m;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedMood = m),
                    child: AnimatedScale(
                      scale: isSelected ? 1.1 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected ? kPrimary.withOpacity(0.1) : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? kPrimary : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Text(_moodEmojis[m]!, style: const TextStyle(fontSize: 28)),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _getMoodName(context, _selectedMood),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildWellnessSliders(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          _buildSliderItem(l10n.moodEnergyLevel, _energy, (v) => setState(() => _energy = v), Icons.bolt_rounded, Colors.amber),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
          _buildSliderItem(l10n.moodStressLevel, _stress, (v) => setState(() => _stress = v), Icons.psychology_rounded, Colors.purple),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
          _buildSliderItem(l10n.moodSleepQuality, _sleep, (v) => setState(() => _sleep = v), Icons.bedtime_rounded, Colors.blue),
        ],
      ),
    );
  }

  Widget _buildSliderItem(String label, double value, Function(double) onChanged, IconData icon, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: kTextDark),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text('${value.toInt()}/5', style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: color,
            inactiveTrackColor: color.withOpacity(0.1),
            thumbColor: kWhite,
            overlayColor: color.withOpacity(0.2),
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10, elevation: 4),
          ),
          child: Slider(
            value: value,
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildNotesField(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: TextField(
        controller: _notesController,
        maxLines: 4,
        style: const TextStyle(fontWeight: FontWeight.w600, color: kTextDark),
        decoration: InputDecoration(
          hintText: l10n.moodNotesHint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          filled: true,
          fillColor: kWhite,
          contentPadding: const EdgeInsets.all(24),
        ),
      ),
    );
  }

  Widget _buildSaveButton(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: ElevatedButton(
        onPressed: _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: kWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ),
        child: Text(l10n.moodSaveAndSupport, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 0.5)),
      ),
    );
  }

  Widget _buildLoadingState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
          const SizedBox(height: 32),
          Text(
            l10n.moodAiListening,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.moodAiPreparingSupport,
            textAlign: TextAlign.center,
            style: const TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
