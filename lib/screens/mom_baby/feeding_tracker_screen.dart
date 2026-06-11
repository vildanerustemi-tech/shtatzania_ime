import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';

class FeedingTrackerScreen extends StatefulWidget {
  const FeedingTrackerScreen({super.key});

  @override
  State<FeedingTrackerScreen> createState() => _FeedingTrackerScreenState();
}

class _FeedingTrackerScreenState extends State<FeedingTrackerScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final BabyTrackerService _service = BabyTrackerService();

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
          title: const Text('Ushqyerja'),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: BabyTheme.primary,
            labelColor: BabyTheme.primary,
            unselectedLabelColor: BabyTheme.textSecondary,
            labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            indicatorWeight: 3,
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 24),
            tabs: const [
              Tab(text: 'Gjiri'),
              Tab(text: 'Formulë'),
              Tab(text: 'Ushqim'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildFeedingList('breast'),
            _buildFeedingList('formula'),
            _buildFeedingList('food'),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddFeedingSheet(),
          backgroundColor: BabyTheme.primary,
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  Widget _buildFeedingList(String type) {
    return StreamBuilder<List<FeedingEntry>>(
      stream: _service.getFeedings(),
      builder: (context, snapshot) {
        final allEntries = snapshot.data ?? [];
        final entries = allEntries.where((e) => e.type == type).toList();

        if (entries.isEmpty) {
          return _buildEmptyState(type);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(24),
          physics: const BouncingScrollPhysics(),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: PremiumTimelineTile(
                time: DateFormat('HH:mm').format(entry.startTime),
                title: _getFeedingTitle(entry),
                subtitle: _getFeedingSubtitle(entry),
                icon: _getFeedingIcon(entry.type),
                iconColor: _getFeedingColor(entry.type),
                isLast: index == entries.length - 1,
              ),
            );
          },
        );
      },
    );
  }

  String _getFeedingTitle(FeedingEntry entry) {
    if (entry.type == 'breast') {
      return 'Gjiri: ${entry.side == 'left' ? 'Majtas' : entry.side == 'right' ? 'Djathtas' : 'Të dy'}';
    } else if (entry.type == 'formula') {
      return 'Formulë';
    }
    return entry.foodName ?? 'Ushqim';
  }

  String _getFeedingSubtitle(FeedingEntry entry) {
    String text = DateFormat('dd MMMM').format(entry.startTime);
    if (entry.amount != null) text += ' • ${entry.amount} ml';
    if (entry.reaction != null) text += ' • ${entry.reaction}';
    return text;
  }

  IconData _getFeedingIcon(String type) {
    switch (type) {
      case 'breast': return Icons.favorite_rounded;
      case 'formula': return Icons.baby_changing_station_rounded;
      case 'food': return Icons.restaurant_rounded;
      default: return Icons.help_outline;
    }
  }

  Color _getFeedingColor(String type) {
    switch (type) {
      case 'breast': return BabyTheme.primary;
      case 'formula': return BabyTheme.accent;
      case 'food': return Colors.orangeAccent;
      default: return Colors.grey;
    }
  }

  Widget _buildEmptyState(String type) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_getFeedingIcon(type), size: 100, color: Colors.grey.withOpacity(0.1)),
          const SizedBox(height: 24),
          Text(
            'Nuk ka të dhëna për ushqyerjen',
            style: BabyTheme.theme.textTheme.titleMedium?.copyWith(color: BabyTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  void _showAddFeedingSheet() {
    final currentType = _tabController.index == 0 ? 'breast' : _tabController.index == 1 ? 'formula' : 'food';
    String? side = 'left';
    double? amount;
    String? foodName;
    String? reaction;
    DateTime startTime = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => GlassCard(
          borderRadius: 32,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 32,
            left: 24,
            right: 24,
            top: 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              Text('Shto Ushqyerje', style: BabyTheme.theme.textTheme.titleLarge),
              const SizedBox(height: 32),
              
              // Time Selector
              PremiumCard(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                color: Colors.grey.shade50,
                onTap: () async {
                  final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(startTime));
                  if (time != null) {
                    setModalState(() => startTime = DateTime(startTime.year, startTime.month, startTime.day, time.hour, time.minute));
                  }
                },
                child: Row(
                  children: [
                    const Icon(Icons.access_time_rounded, color: BabyTheme.textSecondary),
                    const SizedBox(width: 16),
                    Text('Koha', style: BabyTheme.theme.textTheme.bodyLarge),
                    const Spacer(),
                    Text(DateFormat('HH:mm').format(startTime), style: const TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (currentType == 'breast') ...[
                const SectionHeader(title: 'Zgjidh anën'),
                Row(
                  children: ['left', 'right', 'both'].map((s) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(s == 'left' ? 'Majtas' : s == 'right' ? 'Djathtas' : 'Të dyja'),
                        selected: side == s,
                        onSelected: (val) => setModalState(() => side = s),
                        selectedColor: BabyTheme.primary,
                        labelStyle: TextStyle(color: side == s ? Colors.white : BabyTheme.textPrimary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  )).toList(),
                ),
              ],

              if (currentType == 'formula')
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Sasia (ml)',
                    prefixIcon: const Icon(Icons.local_drink_rounded),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => amount = double.tryParse(v),
                ),

              if (currentType == 'food') ...[
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Emri i ushqimit',
                    prefixIcon: const Icon(Icons.restaurant_menu_rounded),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => foodName = v,
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Reaksioni / Shënime',
                    prefixIcon: const Icon(Icons.note_rounded),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => reaction = v,
                ),
              ],

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  _service.addFeeding(FeedingEntry(
                    id: '',
                    type: currentType,
                    startTime: startTime,
                    side: side,
                    amount: amount,
                    foodName: foodName,
                    reaction: reaction,
                  ));
                  Navigator.pop(context);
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
