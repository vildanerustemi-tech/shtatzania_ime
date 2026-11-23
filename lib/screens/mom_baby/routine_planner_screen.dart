import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/services/notification_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';

class RoutinePlannerScreen extends StatefulWidget {
  const RoutinePlannerScreen({super.key});

  @override
  State<RoutinePlannerScreen> createState() => _RoutinePlannerScreenState();
}

class _RoutinePlannerScreenState extends State<RoutinePlannerScreen> {
  final BabyTrackerService _service = BabyTrackerService();
  final NotificationService _notifications = NotificationService();

  // UI translations only; Firestore category values remain unchanged.
  bool get _english => Localizations.localeOf(context).languageCode == 'en';
  String _tr(String sq, String en) => _english ? en : sq;

  String _categoryLabel(String value) {
    switch (value) {
      case 'feeding': return _tr('Ushqyerja', 'Feeding');
      case 'sleep': return _tr('Gjumi', 'Sleep');
      case 'medication': return _tr('Ilaçet', 'Medication');
      case 'vaccine': return _tr('Vaksinat', 'Vaccines');
      case 'other': return _tr('Tjetër', 'Other');
      default: return value;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: Text(_tr('Planifikuesi i Rutinës', 'Routine Planner')),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: StreamBuilder<List<RoutineEntry>>(
          stream: _service.getRoutines(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final routines = snapshot.data ?? [];
            routines.sort((a, b) => a.time.compareTo(b.time));

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDailyProgress(routines),
                        const SizedBox(height: 32),
                        SectionHeader(title: _tr('Agjenda Ditore', 'Daily Schedule')),
                        const SizedBox(height: 16),
                        if (routines.isEmpty)
                          _buildEmptyState()
                        else
                          ...routines.map((r) => _buildRoutineTile(r)),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddRoutineSheet(),
          backgroundColor: BabyTheme.primary,
          label: Text(_tr('Shto Aktivitet', 'Add Activity'), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          icon: const Icon(Icons.add_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildDailyProgress(List<RoutineEntry> routines) {
    final completed = routines.where((r) => r.isCompleted).length;
    final total = routines.length;
    final progress = total == 0 ? 0.0 : completed / total;

    return PremiumCard(
      gradient: LinearGradient(
        colors: [BabyTheme.accent.withOpacity(0.1), BabyTheme.secondary.withOpacity(0.1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      shadow: [],
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          ProgressRing(
            progress: progress,
            color: BabyTheme.accent,
            size: 80,
            strokeWidth: 8,
            centerWidget: Text(
              '${(progress * 100).toInt()}%',
              style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.accent, fontSize: 18),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_tr('Aktivitetet e sotme', "Today's Activities"), style: TextStyle(fontWeight: FontWeight.w700, color: BabyTheme.textSecondary, fontSize: 13)),
                const SizedBox(height: 4),
                Text(_tr('$completed nga $total të kryera', '$completed of $total completed'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white,
                  color: BabyTheme.accent,
                  borderRadius: BorderRadius.circular(10),
                  minHeight: 6,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoutineTile(RoutineEntry routine) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PremiumCard(
        onTap: () => _showEditRoutineSheet(routine),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getCategoryColor(routine.category).withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(_getCategoryIcon(routine.category), color: _getCategoryColor(routine.category), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(routine.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.access_time_filled_rounded, size: 12, color: BabyTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text(routine.time, style: const TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.w800, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            Checkbox(
              value: routine.isCompleted,
              activeColor: BabyTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              onChanged: (val) {
                _service.updateRoutine(RoutineEntry(
                  id: routine.id,
                  title: routine.title,
                  time: routine.time,
                  category: routine.category,
                  isCompleted: val ?? false,
                  days: routine.days,
                  notificationId: routine.notificationId,
                ));
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'feeding': return Icons.restaurant_rounded;
      case 'sleep': return Icons.bedtime_rounded;
      case 'medication': return Icons.medication_rounded;
      case 'vaccine': return Icons.vaccines_rounded;
      default: return Icons.event_note_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'feeding': return Colors.orangeAccent;
      case 'sleep': return Colors.indigoAccent;
      case 'medication': return Colors.redAccent;
      case 'vaccine': return Colors.purpleAccent;
      default: return BabyTheme.accent;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Icon(Icons.calendar_today_outlined, size: 100, color: Colors.grey.withOpacity(0.1)),
          const SizedBox(height: 24),
          Text(_tr('Nuk ka aktivitete të planifikuara', 'No scheduled activities'), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }

  void _showAddRoutineSheet() {
    _showRoutineForm(null);
  }

  void _showEditRoutineSheet(RoutineEntry routine) {
    _showRoutineForm(routine);
  }

  void _showRoutineForm(RoutineEntry? existing) {
    String title = existing?.title ?? '';
    String timeStr = existing?.time ?? '08:00';
    String category = existing?.category ?? 'feeding';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => SingleChildScrollView(
          child: GlassCard(
            borderRadius: 32,
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 32, left: 24, right: 24, top: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 24),
                Text(existing == null ? _tr('Shto Aktivitet', 'Add Activity') : _tr('Edito Aktivitet', 'Edit Activity'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 32),
                TextField(
                  controller: TextEditingController(text: title)..selection = TextSelection.collapsed(offset: title.length),
                  decoration: InputDecoration(
                    labelText: _tr('Emri i aktivitetit', 'Activity name'),
                    prefixIcon: const Icon(Icons.edit_note_rounded),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => title = v,
                ),
                const SizedBox(height: 16),
                PremiumCard(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  color: Colors.grey.shade50,
                  onTap: () async {
                    final initialTime = TimeOfDay(hour: int.parse(timeStr.split(':')[0]), minute: int.parse(timeStr.split(':')[1]));
                    final time = await showTimePicker(context: context, initialTime: initialTime);
                    if (time != null) {
                      setModalState(() => timeStr = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}');
                    }
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.access_time_rounded, color: BabyTheme.textSecondary),
                      const SizedBox(width: 16),
                      Text(_tr('Koha', 'Time'), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const Spacer(),
                      Text(timeStr, style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary, fontSize: 18)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(title: _tr('Kategoria', 'Category')),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['feeding', 'sleep', 'medication', 'vaccine', 'other'].map((c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(_categoryLabel(c)),
                        selected: category == c,
                        onSelected: (v) => setModalState(() => category = c),
                        selectedColor: BabyTheme.primary,
                        labelStyle: TextStyle(color: category == c ? Colors.white : BabyTheme.textPrimary, fontWeight: FontWeight.bold),
                      ),
                    )).toList(),
                  ),
                ),
                const SizedBox(height: 40),
                Row(
                  children: [
                    if (existing != null) ...[
                      Expanded(
                        flex: 1,
                        child: OutlinedButton(
                          onPressed: () {
                            _service.deleteRoutine(existing.id);
                            _notifications.cancelNotification(existing.notificationId);
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(color: Colors.redAccent),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: const Icon(Icons.delete_outline_rounded),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 3,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (title.isNotEmpty) {
                            final int notifId = existing?.notificationId ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);
                            final routine = RoutineEntry(
                              id: existing?.id ?? '',
                              title: title,
                              time: timeStr,
                              category: category,
                              isCompleted: existing?.isCompleted ?? false,
                              days: const [1, 2, 3, 4, 5, 6, 7],
                              notificationId: notifId,
                            );

                            if (existing == null) {
                              await _service.addRoutine(routine);
                            } else {
                              await _service.updateRoutine(routine);
                            }

                            // Schedule daily notification
                            final now = DateTime.now();
                            final parts = timeStr.split(':');
                            DateTime scheduled = DateTime(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
                            if (scheduled.isBefore(now)) scheduled = scheduled.add(const Duration(days: 1));

                            await _notifications.scheduleNotification(
                              id: notifId,
                              title: _tr('Koha për: $title', 'Time for: $title'),
                              body: _tr('Rutina e planifikuar e bebes tuaj.', 'Your baby’s scheduled routine.'),
                              scheduledDate: scheduled,
                            );

                            if (mounted) Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BabyTheme.primary,
                          minimumSize: const Size(double.infinity, 60),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          elevation: 0,
                        ),
                        child: Text(existing == null ? _tr('Ruaj Aktivitetin', 'Save Activity') : _tr('Përditëso', 'Update'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
