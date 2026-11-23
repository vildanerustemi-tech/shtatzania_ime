import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';

class BabyHealthScreen extends StatefulWidget {
  const BabyHealthScreen({super.key});

  @override
  State<BabyHealthScreen> createState() => _BabyHealthScreenState();
}

class _BabyHealthScreenState extends State<BabyHealthScreen> {
  final BabyTrackerService _service = BabyTrackerService();

  String _tr(String sq, String en) =>
      Localizations.localeOf(context).languageCode == 'sq' ? sq : en;

  String _formatDate(DateTime date, String pattern) =>
      DateFormat(pattern, Localizations.localeOf(context).languageCode).format(date);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(title: Text(_tr('Shëndeti i Bebes', 'Baby Health'))),
        body: StreamBuilder<List<BabyHealthEntry>>(
          stream: _service.getHealthLogs(),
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
                        if (logs.isNotEmpty) _buildLatestHealthStatus(logs.first),
                        const SizedBox(height: 32),
                        SectionHeader(title: _tr('Logu i Shëndetit', 'Health History')),
                        const SizedBox(height: 16),
                        if (logs.isEmpty)
                          _buildEmptyState()
                        else
                          ...logs.map((log) => _buildHealthLogCard(log)),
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
          onPressed: () => _showAddHealthSheet(),
          backgroundColor: BabyTheme.primary,
          label: Text(_tr('Shto Kontrollë', 'Add Health Record'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          icon: const Icon(Icons.add_moderator_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildLatestHealthStatus(BabyHealthEntry last) {
    bool hasFever = last.temperature >= 38.0;
    return PremiumCard(
      color: hasFever ? Colors.redAccent.withOpacity(0.05) : BabyTheme.success.withOpacity(0.05),
      shadow: [],
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: hasFever ? Colors.redAccent : Colors.green,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.thermostat_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('Temperatura e fundit', 'Latest Temperature'),
                  style: BabyTheme.theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${last.temperature}°C',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: hasFever ? Colors.redAccent : BabyTheme.textPrimary,
                  ),
                ),
                Text(
                  _formatDate(last.date, 'dd MMM, HH:mm'),
                  style: const TextStyle(fontSize: 12, color: BabyTheme.textSecondary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthLogCard(BabyHealthEntry log) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PremiumCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(log.date, 'dd MMMM yyyy'),
                  style: const TextStyle(fontWeight: FontWeight.w800, color: BabyTheme.textPrimary),
                ),
                Text(
                  '${log.temperature}°C',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: log.temperature >= 38 ? Colors.redAccent : BabyTheme.primary,
                  ),
                ),
              ],
            ),
            if (log.symptoms != null && log.symptoms!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orangeAccent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_tr('Simptomat', 'Symptoms')}: ${log.symptoms}',
                      style: const TextStyle(fontSize: 13, color: BabyTheme.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
            if (log.medications != null && log.medications!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.medication_rounded, size: 16, color: Colors.blueAccent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_tr('Ilaçet', 'Medications')}: ${log.medications}',
                      style: const TextStyle(fontSize: 13, color: BabyTheme.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Icon(Icons.health_and_safety_outlined, size: 100, color: Colors.grey.withOpacity(0.1)),
          const SizedBox(height: 24),
          Text(_tr('Regjistroni temperaturën ose simptomat', 'Record a temperature or symptoms'), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }

  void _showAddHealthSheet() {
    double temp = 36.6;
    String? symptoms;
    String? meds;
    DateTime date = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: SafeArea(
            top: false,
            child: GlassCard(
              borderRadius: 32,
              padding: const EdgeInsets.only(bottom: 24, left: 24, right: 24, top: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: (MediaQuery.sizeOf(context).height - MediaQuery.viewInsetsOf(context).bottom - 120).clamp(120.0, MediaQuery.sizeOf(context).height * 0.72)),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(height: 24),
                      Text(_tr('Shto Shënime Shëndetësore', 'Add Health Record'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 32),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(onPressed: () => setModalState(() => temp = double.parse((temp - 0.1).toStringAsFixed(1))), icon: const Icon(Icons.remove_circle_outline, size: 32)),
                          const SizedBox(width: 20),
                          Text('$temp°C', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: BabyTheme.primary)),
                          const SizedBox(width: 20),
                          IconButton(onPressed: () => setModalState(() => temp = double.parse((temp + 0.1).toStringAsFixed(1))), icon: const Icon(Icons.add_circle_outline, size: 32, color: BabyTheme.primary)),
                        ],
                      ),
                      const SizedBox(height: 32),

                      TextField(
                        decoration: InputDecoration(
                          labelText: _tr('Simptomat', 'Symptoms'),
                          prefixIcon: const Icon(Icons.sick_rounded),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                        ),
                        onChanged: (v) => symptoms = v,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        decoration: InputDecoration(
                          labelText: _tr('Ilaçet e dhëna', 'Medications Given'),
                          prefixIcon: const Icon(Icons.medication_rounded),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                        ),
                        onChanged: (v) => meds = v,
                      ),
                      const SizedBox(height: 32),

                      ElevatedButton(
                        onPressed: () {
                          _service.addHealthEntry(BabyHealthEntry(
                            id: '',
                            date: date,
                            temperature: temp,
                            symptoms: symptoms,
                            medications: meds,
                          ));
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BabyTheme.primary,
                          minimumSize: const Size(double.infinity, 60),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        child: Text(_tr('Ruaj', 'Save'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
