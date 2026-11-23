import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/services/notification_service.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:fl_chart/fl_chart.dart';
import 'feeding_timer_screen.dart';

class BreastfeedingAssistantScreen extends StatefulWidget {
  const BreastfeedingAssistantScreen({super.key});

  @override
  State<BreastfeedingAssistantScreen> createState() => _BreastfeedingAssistantScreenState();
}

class _BreastfeedingAssistantScreenState extends State<BreastfeedingAssistantScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final BabyTrackerService _service = BabyTrackerService();
  final AdService _adService = AdService();
  final NotificationService _notifications = NotificationService();

  bool get _english => AppLocalizations.of(context)!.localeName.startsWith('en');

  String _tr(String sq, String en) => _english ? en : sq;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: Text(_tr('Asistenti i Gjidhënies', 'Breastfeeding Assistant')),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: BabyTheme.primary,
            labelColor: BabyTheme.primary,
            unselectedLabelColor: BabyTheme.textSecondary,
            labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            tabs: [
              Tab(text: _tr('Inventari', 'Inventory')),
              Tab(text: _tr('Statistikat', 'Statistics')),
              Tab(text: _tr('Përkujtuesit', 'Reminders')),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildInventoryTab(),
            _buildStatisticsTab(),
            _buildRemindersTab(),
          ],
        ),
        floatingActionButton: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FloatingActionButton(
              heroTag: 'timer_fab',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedingTimerScreen())),
              backgroundColor: BabyTheme.accent,
              child: const Icon(Icons.timer_rounded, color: Colors.white),
            ),
            const SizedBox(height: 16),
            FloatingActionButton(
              heroTag: 'add_fab',
              onPressed: () => _showAddMilkDialog(),
              backgroundColor: BabyTheme.primary,
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryTab() {
    return StreamBuilder<List<MilkEntry>>(
      stream: _service.getMilkInventory(),
      builder: (context, snapshot) {
        final logs = snapshot.data ?? [];
        final stored = logs.where((e) => e.status == 'stored').toList();
        double totalAmount = stored.fold(0, (sum, item) => sum + item.amount);

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    _buildSummaryCard(totalAmount, stored.length),
                    const SizedBox(height: 32),
                    SectionHeader(title: _tr('Qumështi i Ruajtur', 'Stored Milk')),
                    const SizedBox(height: 16),
                    if (stored.isEmpty)
                      _buildEmptyState(_tr('Nuk ka qumësht në inventar', 'No milk in inventory'))
                    else
                      ...stored.map((milk) => _buildMilkCard(milk)),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard(double total, int count) {
    return PremiumCard(
      gradient: LinearGradient(
        colors: [BabyTheme.primary.withOpacity(0.1), BabyTheme.accent.withOpacity(0.1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem(_tr('Sasia Totale', 'Total Amount'), '${total.toInt()} ml', Icons.opacity_rounded, BabyTheme.primary),
          Container(width: 1, height: 40, color: Colors.grey.withOpacity(0.2)),
          _buildSummaryItem(_tr('Shishe', 'Bottles'), '$count', Icons.liquor_rounded, BabyTheme.accent),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String val, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: BabyTheme.textSecondary)),
        Text(val, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      ],
    );
  }

  Widget _buildMilkCard(MilkEntry milk) {
    final bool isExpired = DateTime.now().isAfter(milk.expirationDate);
    final Duration timeLeft = milk.expirationDate.difference(DateTime.now());
    final String timeStr = isExpired ? _tr('I skaduar', 'Expired') : _tr('Edhe ${timeLeft.inHours}h ${timeLeft.inMinutes % 60}m', '${timeLeft.inHours}h ${timeLeft.inMinutes % 60}m left');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PremiumCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isExpired ? Colors.redAccent.withOpacity(0.1) : BabyTheme.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.opacity_rounded, color: isExpired ? Colors.redAccent : BabyTheme.success),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${milk.amount.toInt()} ml', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  Text(timeStr, style: TextStyle(color: isExpired ? Colors.redAccent : BabyTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => _service.updateMilkEntry(MilkEntry(
                id: milk.id,
                date: milk.date,
                amount: milk.amount,
                status: 'used',
                expirationDate: milk.expirationDate,
              )),
              style: ElevatedButton.styleFrom(
                backgroundColor: BabyTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text(_tr('Përdor', 'Use'), style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsTab() {
    return StreamBuilder<List<MilkEntry>>(
      stream: _service.getMilkInventory(),
      builder: (context, snapshot) {
        final logs = snapshot.data ?? [];
        if (logs.isEmpty) return _buildEmptyState(_tr('Shtoni të dhëna për të parë statistikat', 'Add entries to view statistics'));

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: _tr('Prodhimi Javor (ml)', 'Weekly Production (ml)')),
              const SizedBox(height: 16),
              PremiumCard(
                height: 250,
                padding: const EdgeInsets.fromLTRB(16, 32, 24, 16),
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: 1000,
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, meta) => Text((_english ? ['M', 'T', 'W', 'T', 'F', 'S', 'S'] : ['H', 'M', 'M', 'E', 'P', 'S', 'D'])[v.toInt() % 7], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: List.generate(7, (i) => BarChartGroupData(
                      x: i,
                      barRods: [BarChartRodData(toY: (400 + (i * 100)).toDouble(), color: BabyTheme.primary, width: 16, borderRadius: BorderRadius.circular(4))],
                    )),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const BannerAdWidget(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRemindersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildReminderTile(_tr('Ushqyerja', 'Feeding'), _tr('Çdo 3 orë', 'Every 3 hours'), Icons.restaurant_rounded, BabyTheme.primary),
          const SizedBox(height: 16),
          _buildReminderTile(_tr('Pompimi', 'Pumping'), _tr('Çdo 4 orë', 'Every 4 hours'), Icons.settings_input_component_rounded, BabyTheme.accent),
          const SizedBox(height: 32),
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_tr('Këshillë Profesionale', 'Professional Tip'), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: BabyTheme.primary)),
                const SizedBox(height: 8),
                Text(_tr('Qumështi i pompuar qëndron deri në 4 orë në temperaturë dhome dhe deri në 4 ditë në frigorifer.', 'Freshly expressed breast milk can be stored for up to 4 hours at room temperature and up to 4 days in the refrigerator.'), style: TextStyle(height: 1.5)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildReminderTile(String title, String frequency, IconData icon, Color color) {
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
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                Text(frequency, style: const TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
          Switch.adaptive(value: true, onChanged: (v) {}, activeColor: BabyTheme.primary),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Icon(Icons.opacity_rounded, size: 80, color: Colors.grey.withOpacity(0.1)),
          const SizedBox(height: 16),
          Text(msg, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }

  void _showAddMilkDialog() {
    double amount = 120;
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
                Text(_tr('Shto Qumësht', 'Add Milk'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(onPressed: () => setModalState(() => amount = (amount - 10).clamp(0, 500)), icon: const Icon(Icons.remove_circle_outline, size: 32)),
                    const SizedBox(width: 24),
                    Text('${amount.toInt()} ml', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: BabyTheme.primary)),
                    const SizedBox(width: 24),
                    IconButton(onPressed: () => setModalState(() => amount = (amount + 10).clamp(0, 500)), icon: const Icon(Icons.add_circle_outline, size: 32, color: BabyTheme.primary)),
                  ],
                ),
                const SizedBox(height: 48),
                ElevatedButton(
                  onPressed: () {
                    _service.addMilkEntry(MilkEntry(
                      id: '',
                      date: DateTime.now(),
                      amount: amount,
                      status: 'stored',
                      expirationDate: DateTime.now().add(const Duration(days: 4)),
                    ));
                    Navigator.pop(context);
                    _adService.showInterstitial();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: BabyTheme.primary, minimumSize: const Size(double.infinity, 60)),
                  child: Text(_tr('Ruaj në Inventar', 'Save to Inventory'), style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
