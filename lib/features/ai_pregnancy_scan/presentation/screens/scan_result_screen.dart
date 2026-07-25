import 'package:flutter/material.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/pregnancy_scan.dart';

class ScanResultScreen extends StatelessWidget {
  final PregnancyScan scan;

  const ScanResultScreen({super.key, required this.scan});

  @override
  Widget build(BuildContext context) {
    final analysis = scan.analysis;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rezultati i Analizës AI'),
        actions: [
          IconButton(
            onPressed: () {
              // Share functionality could be added here
            },
            icon: const Icon(Icons.share_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(analysis.summary),
            const SizedBox(height: 24),
            _buildSectionTitle('🩸 Vlerat e Shpjeguara'),
            ...analysis.explainedValues.map((v) => _buildExplainedValueCard(v)),
            const SizedBox(height: 24),
            _buildSectionTitle('📌 Pikat e Rëndësishme'),
            _buildListCard(analysis.importantPoints, Colors.blue),
            const SizedBox(height: 24),
            _buildSectionTitle('⚠️ Kërkojnë Vëmendje'),
            _buildListCard(analysis.attentionPoints, Colors.orange),
            const SizedBox(height: 24),
            _buildSectionTitle('❓ Pyetje për Mjekun'),
            _buildListCard(analysis.doctorQuestions, Colors.green),
            const SizedBox(height: 40),
            _buildDisclaimer(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: BabyTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String summary) {
    return PremiumCard(
      color: BabyTheme.primary.withOpacity(0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: BabyTheme.primary, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Përmbledhja AI',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: BabyTheme.primary,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            summary,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExplainedValueCard(ExplainedValue v) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: PremiumCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    v.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: BabyTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      v.value,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: BabyTheme.primary,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              v.explanation,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black.withOpacity(0.7),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListCard(List<String> items, Color color) {
    if (items.isEmpty) return const SizedBox.shrink();
    return PremiumCard(
      child: Column(
        children: items.map((item) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle_outline_rounded, color: color, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const Text(
        'Vini re: Ky raport është gjeneruar nga AI për qëllime informative. Konsultohuni gjithmonë me mjekun tuaj për interpretim mjekësor.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
      ),
    );
  }
}
