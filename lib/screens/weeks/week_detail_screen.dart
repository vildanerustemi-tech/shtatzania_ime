import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/week_data.dart';
import 'package:shtatzania_ime_new/utils/week_image_mapper.dart';
import 'package:shtatzania_ime_new/data/pregnancy_data.dart';
import 'package:shtatzania_ime_new/data/baby_size_data.dart';
import 'package:shtatzania_ime_new/main.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';

class WeekDetailScreen extends StatefulWidget {
  final WeekData weekData;

  const WeekDetailScreen({super.key, required this.weekData});

  @override
  State<WeekDetailScreen> createState() => _WeekDetailScreenState();
}

class _WeekDetailScreenState extends State<WeekDetailScreen> {
  bool _isExpanded = false;
  late int _currentWeek;
  late WeekData _currentWeekData;

  @override
  void initState() {
    super.initState();
    _currentWeek = widget.weekData.week;
    _currentWeekData = widget.weekData;
    _logAnalytics();
  }

  void _logAnalytics() {
    analyticsService.logWeekViewOpened(_currentWeek);
    analyticsService.logBabyImageViewed(_currentWeek);
    analyticsService.logScreenView('Week $_currentWeek Detail');
  }

  void _updateWeek(int newWeek) {
    if (newWeek >= 1 && newWeek <= 40) {
      setState(() {
        _currentWeek = newWeek;
        _currentWeekData = PregnancyData.weeks[newWeek - 1];
        _isExpanded = false;
      });
      _logAnalytics();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Java $_currentWeek',
                style: const TextStyle(
                  shadows: [Shadow(color: Colors.black26, blurRadius: 10)],
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: _buildPremiumImageSection(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatRow(_currentWeekData),
                  const SizedBox(height: 24),
                  _buildSectionCard(
                    context,
                    'Përmbledhje',
                    _currentWeekData.babyDevelopment,
                    Icons.auto_awesome,
                  ),
                  const SizedBox(height: 20),
                  const BannerAdWidget(),
                  const SizedBox(height: 20),
                  _buildFullTextCard(context, _currentWeekData.fullText),
                  if (_currentWeekData.motherChanges.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildSectionCard(
                      context,
                      'Ndryshimet te Nëna',
                      _currentWeekData.motherChanges,
                      Icons.person,
                    ),
                  ],
                  if (_currentWeekData.tip.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildSectionCard(
                      context,
                      'Këshilla e Javës',
                      _currentWeekData.tip,
                      Icons.lightbulb,
                    ),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumImageSection() {
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! > 0) {
          // Swipe Right -> Previous Week
          _updateWeek(_currentWeek - 1);
        } else if (details.primaryVelocity! < 0) {
          // Swipe Left -> Next Week
          _updateWeek(_currentWeek + 1);
        }
      },
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF1F5), // Soft pink
              Colors.white,
            ],
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            );
          },
          child: Container(
            key: ValueKey<int>(_currentWeek),
            padding: const EdgeInsets.only(top: 60, bottom: 40),
            child: Center(
              child: Image.asset(
                WeekImageMapper.getPregnancyImage(_currentWeek),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset(
                    'assets/images/default.png',
                    fit: BoxFit.contain,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(WeekData data) {
    final week = data.week;
    return Row(
      children: [
        // Left side: 3 cards stacked vertically
        Expanded(
          flex: 2,
          child: Column(
            children: [
              _buildStatItem('Madhësia', babySizeNames[week] ?? data.babySize),
              const SizedBox(height: 10),
              _buildStatItem('Pesha', data.babyWeight.isEmpty ? 'N/A' : data.babyWeight),
              const SizedBox(height: 10),
              _buildStatItem('Gjatësia', data.babyLength.isEmpty ? 'N/A' : data.babyLength),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Right side: 1 single large fruit image
        Expanded(
          flex: 3,
          child: Center(
            child: Image.asset(
              'assets/fruits/week_$week.png',
              width: 160,
              height: 160,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.child_care, size: 80, color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Container(
      width: double.infinity,
      child: Card(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
          child: Column(
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
              const SizedBox(height: 4),
              Text(
                value,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context, String title, String content, IconData icon) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[800],
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFullTextCard(BuildContext context, String fullText) {
    if (fullText.isEmpty) return const SizedBox.shrink();
    
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description_outlined, color: Theme.of(context).colorScheme.primary, size: 20),
                const SizedBox(width: 12),
                const Text(
                  'Informacion i Detajuar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              fullText,
              maxLines: _isExpanded ? null : 4,
              overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[800],
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Text(
                  _isExpanded ? 'Lexo më pak' : 'Lexo më shumë',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
