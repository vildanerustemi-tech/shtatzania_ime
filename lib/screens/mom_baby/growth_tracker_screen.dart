import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class GrowthTrackerScreen extends StatefulWidget {
  const GrowthTrackerScreen({super.key});

  @override
  State<GrowthTrackerScreen> createState() => _GrowthTrackerScreenState();
}

class _GrowthTrackerScreenState extends State<GrowthTrackerScreen> {
  final BabyTrackerService _service = BabyTrackerService();
  final AdService _adService = AdService();
  String _selectedUnit = 'weight'; // 'weight' or 'height'

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: const Text('Rritja e Bebes'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: StreamBuilder<List<GrowthEntry>>(
          stream: _service.getGrowthLogs(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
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
                        if (logs.isNotEmpty) ...[
                          _buildPremiumHeader(logs.first),
                          const SizedBox(height: 32),
                          _buildChartSection(logs),
                          const SizedBox(height: 32),
                        ],
                        const SectionHeader(title: 'Historia e Matjeve'),
                        const SizedBox(height: 16),
                        if (logs.isEmpty)
                          _buildEmptyState()
                        else
                          ...logs.map((log) => _buildGrowthLogTile(log)),
                        const SizedBox(height: 24),
                        const BannerAdWidget(),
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
          onPressed: () => _showAddGrowthDialog(),
          backgroundColor: BabyTheme.primary,
          label: const Text('Shto Matje', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          icon: const Icon(Icons.add_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildPremiumHeader(GrowthEntry last) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'Pesha',
            value: last.weight.toString(),
            unit: 'kg',
            icon: Icons.monitor_weight_outlined,
            color: Colors.blueAccent,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: StatCard(
            title: 'Gjatësia',
            value: last.height.toString(),
            unit: 'cm',
            icon: Icons.straighten_rounded,
            color: Colors.purpleAccent,
          ),
        ),
      ],
    );
  }

  Widget _buildChartSection(List<GrowthEntry> logs) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildTab('Pesha', _selectedUnit == 'weight', () => setState(() => _selectedUnit = 'weight')),
              const SizedBox(width: 12),
              _buildTab('Gjatësia', _selectedUnit == 'height', () => setState(() => _selectedUnit = 'height')),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PremiumCard(
          height: 250,
          padding: const EdgeInsets.fromLTRB(16, 32, 24, 16),
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, meta) => Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text('${v.toInt() + 1}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: BabyTheme.textSecondary)),
                    ),
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: logs.reversed.toList().asMap().entries.map((e) {
                    double val = _selectedUnit == 'weight' ? e.value.weight : e.value.height;
                    return FlSpot(e.key.toDouble(), val);
                  }).toList(),
                  isCurved: true,
                  color: BabyTheme.primary,
                  barWidth: 5,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [BabyTheme.primary.withOpacity(0.3), BabyTheme.primary.withOpacity(0.0)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTab(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? BabyTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? BabyTheme.primary : Colors.grey.shade200),
        ),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : BabyTheme.textSecondary, fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildGrowthLogTile(GrowthEntry log) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: PremiumCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('dd MMMM yyyy').format(log.date),
                    style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.textPrimary, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Matja e muajit',
                    style: TextStyle(color: BabyTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${log.weight} kg', 
                  style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary, fontSize: 16),
                  maxLines: 1,
                ),
                Text('${log.height} cm', 
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: BabyTheme.textSecondary),
                  maxLines: 1,
                ),
              ],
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
          Icon(Icons.straighten_rounded, size: 80, color: Colors.grey.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text('Nuk ka matje ende', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }

  void _showAddGrowthDialog() {
    double weight = 3.5;
    double height = 50;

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
                const Text('Shto Matje të Re', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 32),
                
                _buildValueSelector('Pesha (kg)', weight, (v) => setModalState(() => weight = v), 1, 20),
                const SizedBox(height: 24),
                _buildValueSelector('Gjatësia (cm)', height, (v) => setModalState(() => height = v), 30, 100),

                const SizedBox(height: 48),
                ElevatedButton(
                  onPressed: () {
                    _service.addGrowth(GrowthEntry(id: '', date: DateTime.now(), weight: weight, height: height));
                    Navigator.pop(context);
                    _adService.showInterstitial();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BabyTheme.primary,
                    minimumSize: const Size(double.infinity, 64),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: const Text('Ruaj Matjen', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildValueSelector(String label, double val, Function(double) onChanged, double min, double max) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
            const SizedBox(width: 8),
            Text(val.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: BabyTheme.primary)),
          ],
        ),
        Slider(
          value: val,
          min: min, max: max,
          activeColor: BabyTheme.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
