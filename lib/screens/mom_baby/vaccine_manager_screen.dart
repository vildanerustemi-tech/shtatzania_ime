import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';

class VaccineManagerScreen extends StatefulWidget {
  const VaccineManagerScreen({super.key});

  @override
  State<VaccineManagerScreen> createState() => _VaccineManagerScreenState();
}

class _VaccineManagerScreenState extends State<VaccineManagerScreen> {
  final BabyTrackerService _service = BabyTrackerService();

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(title: const Text('Menaxheri i Vaksinave')),
        body: StreamBuilder<List<VaccineEntry>>(
          stream: _service.getVaccines(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final logs = snapshot.data ?? [];
            final upcoming = logs.where((e) => !e.isCompleted).toList();
            final completed = logs.where((e) => e.isCompleted).toList();

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildVaccineProgress(completed.length, logs.length),
                        const SizedBox(height: 32),
                        const SectionHeader(title: 'Të radhës'),
                        const SizedBox(height: 16),
                        if (upcoming.isEmpty)
                          _buildEmptyState('Nuk ka vaksina të planifikuara')
                        else
                          ...upcoming.map((v) => _buildVaccineCard(v)),
                        const SizedBox(height: 32),
                        const SectionHeader(title: 'Të kryera'),
                        const SizedBox(height: 16),
                        if (completed.isEmpty)
                          _buildEmptyState('Nuk ka vaksina të kryera')
                        else
                          ...completed.map((v) => _buildVaccineCard(v)),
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
          onPressed: () => _showAddVaccineSheet(),
          backgroundColor: BabyTheme.primary,
          label: const Text('Shto Vaksinë', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          icon: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildVaccineProgress(int completed, int total) {
    double progress = total == 0 ? 0 : completed / total;
    return PremiumCard(
      color: Colors.purpleAccent.withOpacity(0.05),
      shadow: [],
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          ProgressRing(
            progress: progress,
            color: Colors.purpleAccent,
            size: 70,
            strokeWidth: 6,
            centerWidget: Text(
              '${(progress * 100).toInt()}%',
              style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.purpleAccent),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Progresi i imunizimit', style: TextStyle(fontWeight: FontWeight.w700, color: BabyTheme.textSecondary)),
                Text(
                  '$completed nga $total vaksina',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: BabyTheme.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccineCard(VaccineEntry vaccine) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PremiumCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: vaccine.isCompleted ? BabyTheme.success.withOpacity(0.2) : Colors.orangeAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                vaccine.isCompleted ? Icons.check_circle_rounded : Icons.pending_rounded,
                color: vaccine.isCompleted ? Colors.green : Colors.orangeAccent,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vaccine.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('dd MMMM yyyy').format(vaccine.date),
                    style: const TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(msg, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showAddVaccineSheet() {
    String name = '';
    DateTime date = DateTime.now();
    bool isDone = false;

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
              const Text('Planifiko Vaksinë', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 24),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Emri i vaksinës',
                  prefixIcon: const Icon(Icons.vaccines_rounded),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                ),
                onChanged: (v) => name = v,
              ),
              const SizedBox(height: 16),
              PremiumCard(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                color: Colors.grey.shade50,
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 1000)),
                  );
                  if (d != null) setModalState(() => date = d);
                },
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, color: BabyTheme.textSecondary, size: 20),
                    const SizedBox(width: 16),
                    const Text('Data', style: TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text(DateFormat('dd/MM/yyyy').format(date), style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('E kryer', style: TextStyle(fontWeight: FontWeight.bold)),
                value: isDone,
                onChanged: (v) => setModalState(() => isDone = v),
                activeColor: BabyTheme.primary,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  if (name.isNotEmpty) {
                    _service.addVaccine(VaccineEntry(id: '', name: name, date: date, isCompleted: isDone));
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyTheme.primary,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Ruaj', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
