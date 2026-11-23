import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class SleepTrackerScreen extends StatefulWidget {
  const SleepTrackerScreen({super.key});

  @override
  State<SleepTrackerScreen> createState() => _SleepTrackerScreenState();
}

class _SleepTrackerScreenState extends State<SleepTrackerScreen> {
  final BabyTrackerService _service = BabyTrackerService();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(title: Text(l10n.sleepTracker)),
        body: StreamBuilder<List<SleepEntry>>(
          stream: _service.getSleepLogs(),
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
                        if (logs.isNotEmpty) _buildDailySummary(logs, l10n),
                        const SizedBox(height: 32),
                        SectionHeader(title: l10n.sleepHistory),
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
                                  time: DateFormat('HH:mm').format(log.startTime),
                                  title: log.isNightSleep ? l10n.nightSleep : l10n.dayNap,
                                  subtitle: '${DateFormat('dd MMM').format(log.startTime)} • ${log.duration.inHours}h ${log.duration.inMinutes % 60}m',
                                  icon: log.isNightSleep ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                                  iconColor: log.isNightSleep ? Colors.indigoAccent : Colors.orangeAccent,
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
          onPressed: () => _showAddSleepSheet(),
          backgroundColor: BabyTheme.primary,
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  Widget _buildDailySummary(List<SleepEntry> logs, AppLocalizations l10n) {
    final today = DateTime.now();
    final todayLogs = logs.where((e) => e.startTime.day == today.day && e.startTime.month == today.month).toList();

    Duration totalDuration = Duration.zero;
    for (var log in todayLogs) {
      totalDuration += log.duration;
    }

    double progress = (totalDuration.inHours / 14).clamp(0.0, 1.0); // Assuming 14h goal

    return PremiumCard(
      color: BabyTheme.accent.withOpacity(0.05),
      shadow: const [],
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          ProgressRing(
            progress: progress,
            color: BabyTheme.accent,
            size: 80,
            strokeWidth: 8,
            centerWidget: const Icon(Icons.bedtime_rounded, color: BabyTheme.accent, size: 30),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.todayTotal, style: const TextStyle(fontWeight: FontWeight.w700, color: BabyTheme.textSecondary)),
                Text(
                  '${totalDuration.inHours}h ${totalDuration.inMinutes % 60}m',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: BabyTheme.textPrimary),
                ),
                Text(l10n.sleepGoal, style: const TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Icon(Icons.bedtime_outlined, size: 100, color: Colors.grey.withOpacity(0.1)),
          const SizedBox(height: 24),
          Text(l10n.noSleepData, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }

  void _showAddSleepSheet() {
    final l10n = AppLocalizations.of(context)!;
    DateTime startTime = DateTime.now().subtract(const Duration(hours: 1));
    DateTime endTime = DateTime.now();
    bool isNight = false;
    int wakeUps = 0;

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
              Text(l10n.addSleep, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 32),

              SwitchListTile(
                title: Text(l10n.nightSleep, style: const TextStyle(fontWeight: FontWeight.bold)),
                secondary: const Icon(Icons.nightlight_round, color: Colors.indigoAccent),
                value: isNight,
                onChanged: (val) => setModalState(() => isNight = val),
                activeColor: BabyTheme.primary,
              ),
              const SizedBox(height: 16),

              _buildDateTimePickerTile(l10n.startTime, startTime, (val) => setModalState(() => startTime = val)),
              const SizedBox(height: 12),
              _buildDateTimePickerTile(l10n.endTime, endTime, (val) => setModalState(() => endTime = val)),

              if (isNight) ...[
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text(l10n.wakeUps, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(onPressed: () => setModalState(() => wakeUps = (wakeUps - 1).clamp(0, 20)), icon: const Icon(Icons.remove_circle_outline)),
                    Text('$wakeUps', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                    IconButton(onPressed: () => setModalState(() => wakeUps++), icon: const Icon(Icons.add_circle_outline, color: BabyTheme.primary)),
                  ],
                ),
              ],

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  _service.addSleep(SleepEntry(
                    id: '',
                    startTime: startTime,
                    endTime: endTime,
                    isNightSleep: isNight,
                    wakeUps: wakeUps,
                  ));
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyTheme.primary,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(l10n.save, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimePickerTile(String label, DateTime value, Function(DateTime) onSelected) {
    return PremiumCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: Colors.grey.shade50,
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime.now().subtract(const Duration(days: 30)),
          lastDate: DateTime.now(),
        );
        if (date != null) {
          final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(value));
          if (time != null) {
            onSelected(DateTime(date.year, date.month, date.day, time.hour, time.minute));
          }
        }
      },
      child: Row(
        children: [
          const Icon(Icons.calendar_today_rounded, color: BabyTheme.textSecondary, size: 20),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(DateFormat('dd MMM, HH:mm').format(value), style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary)),
        ],
      ),
    );
  }
}
