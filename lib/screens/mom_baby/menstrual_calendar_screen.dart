import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';

class MenstrualCalendarScreen extends StatefulWidget {
  const MenstrualCalendarScreen({super.key});

  @override
  State<MenstrualCalendarScreen> createState() => _MenstrualCalendarScreenState();
}

class _MenstrualCalendarScreenState extends State<MenstrualCalendarScreen> {
  final BabyTrackerService _service = BabyTrackerService();
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<MenstrualEntry> _entries = [];

  bool get _english => Localizations.localeOf(context).languageCode == 'en';
  String _t(String sq, String en) => _english ? en : sq;
  String _date(DateTime date, String pattern) => DateFormat(pattern, _english ? 'en' : 'sq').format(date);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(title: Text(_t('Kalendari Menstrual', 'Menstrual Calendar'))),
        body: StreamBuilder<List<MenstrualEntry>>(
          stream: _service.getMenstrualLogs(),
          builder: (context, snapshot) {
            _entries = snapshot.data ?? [];

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                    child: Column(
                      children: [
                        _buildCalendar(),
                        const SizedBox(height: 32),
                        SectionHeader(title: _t('Parashikimet', 'Predictions')),
                        const SizedBox(height: 16),
                        _buildPredictions(),
                        const SizedBox(height: 32),
                        SectionHeader(title: _t('Historia e Cikleve', 'Cycle History')),
                        const SizedBox(height: 16),
                        if (_entries.isEmpty)
                          _buildEmptyState()
                        else
                          ..._entries.take(5).map((e) => _buildCycleCard(e)),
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
          onPressed: () => _showAddEntrySheet(),
          backgroundColor: BabyTheme.primary,
          label: Text(_t('Shto Periodat', 'Add Period'), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          icon: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return PremiumCard(
      padding: const EdgeInsets.all(12),
      child: TableCalendar(
        firstDay: DateTime.now().subtract(const Duration(days: 365)),
        lastDay: DateTime.now().add(const Duration(days: 365)),
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        locale: _english ? 'en_US' : 'sq_AL',
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        onFormatChanged: (format) => setState(() => _calendarFormat = format),
        calendarStyle: CalendarStyle(
          selectedDecoration: const BoxDecoration(color: BabyTheme.primary, shape: BoxShape.circle),
          todayDecoration: BoxDecoration(color: BabyTheme.primary.withOpacity(0.2), shape: BoxShape.circle),
          todayTextStyle: const TextStyle(color: BabyTheme.primary, fontWeight: FontWeight.bold),
          markerDecoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
        ),
        eventLoader: (day) {
          return _entries.where((e) {
            if (e.endDate == null) return isSameDay(e.startDate, day);
            return (day.isAfter(e.startDate.subtract(const Duration(days: 1))) &&
                day.isBefore(e.endDate!.add(const Duration(days: 1))));
          }).toList();
        },
      ),
    );
  }

  Widget _buildPredictions() {
    if (_entries.isEmpty) return _buildEmptyStateMini(_t('Shtoni ciklin e fundit për të parë parashikimet', 'Add your latest cycle to see predictions'));

    final lastEntry = _entries.first;
    final nextPeriod = lastEntry.startDate.add(Duration(days: lastEntry.cycleLength));
    final fertileStart = nextPeriod.subtract(const Duration(days: 16));
    final fertileEnd = nextPeriod.subtract(const Duration(days: 12));

    return Column(
      children: [
        _PredictionCard(
          title: _t('Periodat e ardhshme', 'Next Period'),
          value: _date(nextPeriod, 'dd MMMM'),
          icon: Icons.water_drop_rounded,
          color: Colors.redAccent,
        ),
        const SizedBox(height: 16),
        _PredictionCard(
          title: _t('Dritarja Fertile', 'Fertile Window'),
          value: '${_date(fertileStart, 'dd')} - ${_date(fertileEnd, 'dd MMMM')}',
          icon: Icons.favorite_rounded,
          color: Colors.pinkAccent,
        ),
      ],
    );
  }

  Widget _buildCycleCard(MenstrualEntry e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: PremiumCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.calendar_today_rounded, color: Colors.redAccent),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_date(e.startDate, 'dd MMM')} - ${e.endDate != null ? _date(e.endDate!, 'dd MMM') : _t('Vazhdon', 'Ongoing')}',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: BabyTheme.textPrimary),
                  ),
                  Text('${_t('Cikli', 'Cycle')}: ${e.cycleLength} ${_t('ditë', 'days')}', style: const TextStyle(color: BabyTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(Icons.calendar_month_outlined, size: 80, color: Colors.grey.withOpacity(0.1)),
          const SizedBox(height: 16),
          Text(_t('Nuk ka të dhëna ende', 'No records yet'), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildEmptyStateMini(String msg) {
    return PremiumCard(
      color: Colors.grey.shade50,
      shadow: [],
      child: Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.w600)),
    );
  }

  void _showAddEntrySheet() {
    DateTime start = DateTime.now();
    DateTime? end;
    int cycle = 28;

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => StatefulBuilder(
          builder: (context, setModalState) => GlassCard(
            borderRadius: 32,
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 32, left: 24, right: 24, top: 32),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 24),
                  Text(_t('Regjistro Periodat', 'Log Period'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 32),

                  _buildDateTile(_t('Data e fillimit', 'Start Date'), start, (d) => setModalState(() => start = d)),
                  const SizedBox(height: 12),
                  _buildDateTile(_t('Data e mbarimit', 'End Date'), end, (d) => setModalState(() => end = d), isOptional: true),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Text(_t('Gjatësia e ciklit', 'Cycle Length'), style: TextStyle(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      IconButton(onPressed: () => setModalState(() => cycle = (cycle - 1).clamp(20, 45)), icon: const Icon(Icons.remove_circle_outline)),
                      Text('$cycle ${_t('ditë', 'days')}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: BabyTheme.primary)),
                      IconButton(onPressed: () => setModalState(() => cycle = (cycle + 1).clamp(20, 45)), icon: const Icon(Icons.add_circle_outline, color: BabyTheme.primary)),
                    ],
                  ),

                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      _service.addMenstrualEntry(MenstrualEntry(id: '', startDate: start, endDate: end, cycleLength: cycle));
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BabyTheme.primary,
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(_t('Ruaj', 'Save'), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),
        ),
    );
  }

  Widget _buildDateTile(String label, DateTime? value, Function(DateTime) onSelected, {bool isOptional = false}) {
    return PremiumCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: Colors.grey.shade50,
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime.now().subtract(const Duration(days: 90)),
          lastDate: DateTime.now().add(const Duration(days: 30)),
        );
        if (d != null) onSelected(d);
      },
      child: Row(
        children: [
          const Icon(Icons.calendar_today_rounded, color: BabyTheme.textSecondary, size: 20),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(
            value != null ? DateFormat('dd/MM/yyyy').format(value) : (isOptional ? _t('Zgjidh', 'Select') : ''),
            style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary),
          ),
        ],
      ),
    );
  }
}

class _PredictionCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _PredictionCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: BabyTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: BabyTheme.textPrimary)),
              ],
            ),
          )
        ],
      ),
    );
  }
}
