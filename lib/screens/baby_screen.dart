import 'package:flutter/material.dart';
import 'package:moja_bremenost/data/pregnancy_data.dart';
import 'package:moja_bremenost/models/week_data.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';

class BabyScreen extends StatefulWidget {
  final int? initialWeek;
  const BabyScreen({super.key, this.initialWeek});

  @override
  State<BabyScreen> createState() => _BabyScreenState();
}

class _BabyScreenState extends State<BabyScreen> {
  late int selectedWeek;

  @override
  void initState() {
    super.initState();
    selectedWeek = widget.initialWeek ?? 1;
    // Ensure selectedWeek is within bounds [1, 40]
    if (selectedWeek < 1) selectedWeek = 1;
    if (selectedWeek > 40) selectedWeek = 40;
  }

  @override
  Widget build(BuildContext context) {
    WeekData data = PregnancyData.weeks[selectedWeek - 1];

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text('Развој на бебето'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF4E342E),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 60,
              margin: const EdgeInsets.symmetric(vertical: 10),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: PregnancyData.weeks.length,
                itemBuilder: (context, index) {
                  int week = index + 1;
                  bool isSelected = week == selectedWeek;
                  return GestureDetector(
                    onTap: () => setState(() => selectedWeek = week),
                    child: Container(
                      width: 50,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFE8A0BF) : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                                color: const Color(0xFFE8A0BF).withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4))
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '$week',
                          style: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xFF4E342E),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      height: 250,
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 20,
                              offset: const Offset(0, 10))
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Image.asset(
                          'assets/images/week_$selectedWeek.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.child_care,
                                  size: 100, color: Color(0xFFE8A0BF)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildInfoCard(
                        'Недела $selectedWeek', data.babyDevelopment, Icons.auto_awesome),
                    const SizedBox(height: 16),
                    _buildInfoCard('Големина',
                        'Вашето бебе е со големина на ${data.babySize}.', Icons.straighten),
                    const SizedBox(height: 16),
                    _buildInfoCard('Детали за развојот', data.fullText, Icons.info_outline),
                    if (data.babyWeight.isNotEmpty || data.babyLength.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8A0BF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            if (data.babyWeight.isNotEmpty)
                              _buildStat('Тежина', data.babyWeight, Icons.monitor_weight_outlined),
                            if (data.babyLength.isNotEmpty)
                              _buildStat('Должина', data.babyLength, Icons.straighten_rounded),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFE8A0BF)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF8D6E63))),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
      ],
    );
  }

  Widget _buildInfoCard(String title, String content, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFE8A0BF), size: 20),
              const SizedBox(width: 10),
              Text(title,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4E342E))),
            ],
          ),
          const SizedBox(height: 12),
          Text(content,
              style: TextStyle(fontSize: 15, color: Colors.grey[700], height: 1.5)),
        ],
      ),
    );
  }
}
