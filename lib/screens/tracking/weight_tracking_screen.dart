import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/widgets/custom_button.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class WeightTrackingScreen extends StatefulWidget {
  const WeightTrackingScreen({super.key});

  @override
  State<WeightTrackingScreen> createState() => _WeightTrackingScreenState();
}

class _WeightTrackingScreenState extends State<WeightTrackingScreen> {
  final _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final _weightController = TextEditingController();

  void _addEntry() async {
    final weight = double.tryParse(_weightController.text);
    if (weight == null) return;

    final userId = _authService.currentUser?.uid;
    if (userId != null) {
      final userRef = _db.collection('users').doc(userId);
      await userRef.set({'lastActive': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      await userRef.collection('weight_logs').add({
        'value': weight,
        'timestamp': FieldValue.serverTimestamp(),
      });
      _weightController.clear();
      if (mounted) Navigator.pop(context);
    }
  }

  Stream<QuerySnapshot> _getTrackingStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('weight_logs')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> _deleteEntry(String userId, String docId) async {
    await _db.collection('users').doc(userId).collection('weight_logs').doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentUser?.uid ?? '';
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.weightTrackingTitle)),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getTrackingStream(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (docs.isNotEmpty) ...[
                  Text(l10n.weightProgress, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 24),
                  SizedBox(height: 200, child: _buildChart(docs)),
                  const SizedBox(height: 24),
                  const BannerAdWidget(),
                  const SizedBox(height: 24),
                ],
                Text(l10n.history, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 16),
                if (docs.isEmpty)
                  Center(child: Text(l10n.noRecordsYet, style: const TextStyle(color: Colors.grey)))
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final date = (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: ListTile(
                          title: Text('${data['value']} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(DateFormat('dd/MM/yyyy').format(date)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () => _deleteEntry(userId, docs[index].id),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildChart(List<QueryDocumentSnapshot> docs) {
    final reversedDocs = docs.reversed.toList();
    List<FlSpot> spots = [];
    for (int i = 0; i < reversedDocs.length; i++) {
      final val = (reversedDocs[i].data() as Map<String, dynamic>)['value'] as double;
      spots.add(FlSpot(i.toDouble(), val));
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Theme.of(context).colorScheme.primary,
            barWidth: 4,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(show: true, color: Theme.of(context).colorScheme.primary.withOpacity(0.1)),
          ),
        ],
      ),
    );
  }

  void _showAddDialog() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.addNewWeight, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.weightKg,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
            const SizedBox(height: 32),
            CustomButton(text: l10n.ruaj, onPressed: _addEntry),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
