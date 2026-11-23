import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class DiaperTrackerScreen extends StatefulWidget {
  const DiaperTrackerScreen({super.key});

  @override
  State<DiaperTrackerScreen> createState() => _DiaperTrackerScreenState();
}

class _DiaperTrackerScreenState extends State<DiaperTrackerScreen> {
  final BabyTrackerService _service = BabyTrackerService();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(title: Text(l10n.diapers)),
        body: StreamBuilder<List<DiaperEntry>>(
          stream: _service.getDiaperLogs(),
          builder: (context, snapshot) {
            final logs = snapshot.data ?? [];

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (logs.isNotEmpty) _buildDailyStats(logs, l10n),
                        const SizedBox(height: 32),
                        SectionHeader(title: l10n.diaperHistory),
                        const SizedBox(height: 16),
                        if (logs.isEmpty)
                          _buildEmptyState(l10n)
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: logs.length,
                            itemBuilder: (context, index) {
                              final log = logs[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: PremiumTimelineTile(
                                  time: DateFormat('HH:mm').format(log.time),
                                  title: _getTypeLabel(log.type, l10n),
                                  subtitle: '${DateFormat('dd MMM').format(log.time)}${log.notes != null ? " • ${log.notes}" : ""}',
                                  icon: Icons.child_care_rounded,
                                  iconColor: _getColor(log.type),
                                  isLast: index == logs.length - 1,
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddDiaperSheet(),
          backgroundColor: BabyTheme.primary,
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  Widget _buildDailyStats(List<DiaperEntry> logs, AppLocalizations l10n) {
    final today = DateTime.now();
    final todayLogs = logs.where((e) => e.time.day == today.day && e.time.month == today.month).toList();

    int wet = todayLogs.where((e) => e.type == 'wet').length;
    int dirty = todayLogs.where((e) => e.type == 'dirty').length;
    int mixed = todayLogs.where((e) => e.type == 'mixed').length;

    return Row(
      children: [
        Expanded(child: _StatMiniCard(l10n.wet, wet.toString(), Colors.blueAccent)),
        const SizedBox(width: 12),
        Expanded(child: _StatMiniCard(l10n.dirty, dirty.toString(), Colors.brown)),
        const SizedBox(width: 12),
        Expanded(child: _StatMiniCard(l10n.mixed, mixed.toString(), Colors.green)),
      ],
    );
  }

  Widget _StatMiniCard(String title, String val, Color color) {
    return PremiumCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(val, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: BabyTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Icon(Icons.child_care_outlined, size: 100, color: Colors.grey.withOpacity(0.1)),
          const SizedBox(height: 24),
          Text(l10n.noDiaperData, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }

  Color _getColor(String type) {
    switch (type) {
      case 'wet': return Colors.blueAccent;
      case 'dirty': return Colors.brown;
      case 'mixed': return Colors.green;
      default: return Colors.grey;
    }
  }

  String _getTypeLabel(String type, AppLocalizations l10n) {
    switch (type) {
      case 'wet': return l10n.wet;
      case 'dirty': return l10n.dirty;
      case 'mixed': return l10n.mixed;
      default: return type;
    }
  }

  void _showAddDiaperSheet() {
    final l10n = AppLocalizations.of(context)!;
    DateTime selectedTime = DateTime.now();
    String type = 'wet';
    String? notes;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => GlassCard(
          borderRadius: 32,
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 32, left: 24, right: 24, top: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              Text(l10n.addDiaper, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 32),

              SectionHeader(title: l10n.diaperType),
              const SizedBox(height: 8),
              Row(
                children: ['wet', 'dirty', 'mixed'].map((t) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(t == 'wet' ? l10n.wet : t == 'dirty' ? l10n.dirty : l10n.mixed),
                      selected: type == t,
                      onSelected: (val) => setModalState(() => type = t),
                      selectedColor: _getColor(t).withOpacity(0.8),
                      labelStyle: TextStyle(color: type == t ? Colors.white : BabyTheme.textPrimary, fontWeight: FontWeight.bold),
                    ),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 24),

              PremiumCard(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                color: Colors.grey.shade50,
                onTap: () async {
                  final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(selectedTime));
                  if (time != null) {
                    setModalState(() => selectedTime = DateTime(selectedTime.year, selectedTime.month, selectedTime.day, time.hour, time.minute));
                  }
                },
                child: Row(
                  children: [
                    const Icon(Icons.access_time_rounded, color: BabyTheme.textSecondary),
                    const SizedBox(width: 16),
                    Text(l10n.timeLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text(DateFormat('HH:mm').format(selectedTime), style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                decoration: InputDecoration(
                  labelText: l10n.notesOptional,
                  prefixIcon: const Icon(Icons.note_rounded),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                ),
                onChanged: (v) => notes = v,
              ),

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  _service.addDiaper(DiaperEntry(
                    id: '',
                    time: selectedTime,
                    type: type,
                    notes: notes,
                  ));
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyTheme.primary,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(l10n.save, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
