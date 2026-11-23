import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:fl_chart/fl_chart.dart';

class RecoveryTrackerScreen extends StatefulWidget {
  const RecoveryTrackerScreen({super.key});

  @override
  State<RecoveryTrackerScreen> createState() => _RecoveryTrackerScreenState();
}

class _RecoveryTrackerScreenState extends State<RecoveryTrackerScreen> {
  final BabyTrackerService _service = BabyTrackerService();
  final AdService _adService = AdService();

  bool get _english => Localizations.localeOf(context).languageCode == 'en';
  String _t(String sq, String en) => _english ? en : sq;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: Text(_t('Rimëkëmbja pas Lindjes', 'Postpartum Recovery')),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: StreamBuilder<List<RecoveryEntry>>(
          stream: _service.getRecoveryLogs(),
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
                          SectionHeader(title: _t('Analiza e Dhimbjes', 'Pain Analysis')),
                          const SizedBox(height: 16),
                          _buildPainChart(logs),
                          const SizedBox(height: 32),
                        ],
                        SectionHeader(title: _t('Kronologjia e Shërimit', 'Recovery Timeline')),
                        const SizedBox(height: 16),
                        if (logs.isEmpty)
                          _buildEmptyState()
                        else
                          ...logs.map((log) => _buildTimelineItem(log, log == logs.last)),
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
          onPressed: () => _showAddEntrySheet(),
          backgroundColor: BabyTheme.primary,
          label: Text(_t('Shëno Gjendjen', 'Log Your Recovery'), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          icon: const Icon(Icons.add_task_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildPremiumHeader(RecoveryEntry last) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              _buildProgressCircle(last.painLevel),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_t('Statusi i fundit', 'Latest Status'), style: TextStyle(fontWeight: FontWeight.w700, color: BabyTheme.textSecondary, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(
                      last.painLevel <= 3 ? _t('Rimëkëmbje e mirë', 'Recovering Well') : _t('Kërkohet pushim', 'Rest Recommended'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    _buildMiniBadge(
                      _translateBleeding(last.bleedingLevel),
                      Colors.redAccent,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (last.cSectionStatus != null && last.cSectionStatus!.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(),
            ),
            Row(
              children: [
                const Icon(Icons.security_rounded, color: BabyTheme.primary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${_t('Plaga e cezarianes', 'C-section wound')}: ${last.cSectionStatus}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressCircle(int pain) {
    double progress = (10 - pain) / 10;
    Color color = pain <= 3 ? Colors.green : pain <= 6 ? Colors.orange : Colors.redAccent;
    return ProgressRing(
      progress: progress,
      color: color,
      size: 80,
      strokeWidth: 8,
      centerWidget: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$pain', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
          Text(_t('DHIMBJA', 'PAIN'), style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMiniBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11)),
    );
  }

  Widget _buildPainChart(List<RecoveryEntry> logs) {
    final reversedLogs = logs.reversed.toList();
    return PremiumCard(
      height: 220,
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
                getTitlesWidget: (v, meta) {
                  if (v % 2 != 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text('${v.toInt() + 1}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: BabyTheme.textSecondary)),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: reversedLogs.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.painLevel.toDouble())).toList(),
              isCurved: true,
              color: BabyTheme.primary,
              barWidth: 5,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [BabyTheme.primary.withOpacity(0.2), BabyTheme.primary.withOpacity(0.0)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(RecoveryEntry log, bool isLast) {
    return PremiumTimelineTile(
      time: DateFormat('dd MMM').format(log.date),
      title: _t('Dita e shërimit', 'Recovery Day'),
      subtitle: '${_t('Dhimbja', 'Pain')}: ${log.painLevel}/10 • ${_t('Gjakderdhja', 'Bleeding')}: ${_translateBleeding(log.bleedingLevel)}',
      icon: Icons.healing_rounded,
      iconColor: _getPainColor(log.painLevel),
      isLast: isLast,
    );
  }

  Color _getPainColor(int level) {
    if (level <= 3) return Colors.green;
    if (level <= 6) return Colors.orange;
    return Colors.redAccent;
  }

  String _translateBleeding(String level) {
    switch (level) {
      case 'none': return _t('Asnjë', 'None');
      case 'light': return _t('Pak', 'Light');
      case 'medium': return _t('Mesatare', 'Moderate');
      case 'heavy': return _t('Shumë', 'Heavy');
      default: return level;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Icon(Icons.spa_outlined, size: 100, color: Colors.grey.withOpacity(0.1)),
          const SizedBox(height: 24),
          Text(_t('Nuk ka të dhëna për shërimin', 'No recovery records yet'), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }

  void _showAddEntrySheet() {
    int pain = 3;
    String bleeding = 'none';
    String? cSection;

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
              Text(_t('Si ndiheni sot?', 'How are you feeling today?'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 32),

              SectionHeader(title: '${_t('Niveli i Dhimbjes', 'Pain Level')}: $pain'),
              Slider(
                value: pain.toDouble(),
                min: 0, max: 10, divisions: 10,
                activeColor: BabyTheme.primary,
                onChanged: (v) => setModalState(() => pain = v.toInt()),
              ),

              const SizedBox(height: 24),
              SectionHeader(title: _t('Gjakderdhja', 'Bleeding')),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['none', 'light', 'medium', 'heavy'].map((l) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_translateBleeding(l)),
                      selected: bleeding == l,
                      onSelected: (v) => setModalState(() => bleeding = l),
                      selectedColor: BabyTheme.primary,
                      labelStyle: TextStyle(color: bleeding == l ? Colors.white : BabyTheme.textPrimary, fontWeight: FontWeight.bold),
                    ),
                  )).toList(),
                ),
              ),

              const SizedBox(height: 24),
              TextField(
                decoration: InputDecoration(
                  labelText: _t('Gjendja e plagës (nëse ka)', 'Wound condition (if applicable)'),
                  prefixIcon: const Icon(Icons.medical_services_outlined),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                ),
                onChanged: (v) => cSection = v,
              ),

              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  _service.addRecoveryEntry(RecoveryEntry(
                    id: '',
                    date: DateTime.now(),
                    bleedingLevel: bleeding,
                    painLevel: pain,
                    cSectionStatus: cSection,
                  ));
                  Navigator.pop(context);
                  _adService.showInterstitial();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyTheme.primary,
                  minimumSize: const Size(double.infinity, 64),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: Text(_t('Ruaj Regjistrimin', 'Save Entry'), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
