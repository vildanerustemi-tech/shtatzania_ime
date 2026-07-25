import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

  void _save() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    await context.read<MoodController>().addMood(
      userId: userId,
      mood: _selectedMood,
      energy: _energy,
      stress: _stress,
      sleep: _sleep,
      notes: _notesController.text,
      week: widget.pregnancyWeek,
      language: 'sq', // Default to Albanian
    );

    if (mounted) {
      final controller = context.read<MoodController>();
      if (controller.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gabim: ${controller.error}')),
        );
      } else {
        Navigator.pop(context);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Si ndiheni sot?')),
      body: Consumer<MoodController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return _buildLoadingState();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMoodSelector(),
                const SizedBox(height: 32),
                _buildSlider('Niveli i energjisë', _energy, (v) => setState(() => _energy = v), Icons.bolt_rounded, Colors.amber),
                const SizedBox(height: 20),
                _buildSlider('Niveli i stresit', _stress, (v) => setState(() => _stress = v), Icons.psychology_rounded, Colors.purple),
                const SizedBox(height: 20),
                _buildSlider('Cilësia e gjumit', _sleep, (v) => setState(() => _sleep = v), Icons.bedtime_rounded, Colors.blue),
                const SizedBox(height: 32),
                _buildNotesField(),
                const SizedBox(height: 48),
                _buildSaveButton(),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: BabyTheme.primary),
          const SizedBox(height: 24),
          const Text(
            'AI po analizon emocionet tuaja...',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BabyTheme.primary),
          ),
          const SizedBox(height: 8),
          const Text('Kjo mund të zgjasë pak sekonda', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildMoodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Zgjidhni disponimin tuaj', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: MoodType.values.map((m) {
            bool isSelected = _selectedMood == m;
            return GestureDetector(
              onTap: () => setState(() => _selectedMood = m),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected ? BabyTheme.primary.withOpacity(0.1) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isSelected ? BabyTheme.primary : Colors.grey.shade200, width: 2),
                ),
                child: Text(_moodEmojis[m]!, style: const TextStyle(fontSize: 28)),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSlider(String label, double value, Function(double) onChanged, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            Text('${value.toInt()}/5', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        Slider(
          value: value,
          min: 1,
          max: 5,
          divisions: 4,
          activeColor: color,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildNotesField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Shënime / Ditari AI', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextField(
          controller: _notesController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Si u ndjeve sot? Shkruaj diçka...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'AI do t\'ju ofrojë mbështetje emocionale bazuar në këto shënime.',
          style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _save,
      style: ElevatedButton.styleFrom(
        backgroundColor: BabyTheme.primary,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: const Text('RUAJ DHE MERR MBËSHTETJE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }
}
