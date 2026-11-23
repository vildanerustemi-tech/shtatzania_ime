import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/widgets/custom_button.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class BPTrackingScreen extends StatefulWidget {
  const BPTrackingScreen({super.key});

  @override
  State<BPTrackingScreen> createState() => _BPTrackingScreenState();
}

class _BPTrackingScreenState extends State<BPTrackingScreen> {
  final _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();

  void _addEntry() async {
    final sys = int.tryParse(_systolicController.text);
    final dia = int.tryParse(_diastolicController.text);
    if (sys == null || dia == null) return;

    final userId = _authService.currentUser?.uid;
    if (userId != null) {
      final userRef = _db.collection('users').doc(userId);
      await userRef.set({'lastActive': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      await userRef.collection('blood_pressure_logs').add({
        'systolic': sys,
        'diastolic': dia,
        'timestamp': FieldValue.serverTimestamp(),
      });
      _systolicController.clear();
      _diastolicController.clear();
      if (mounted) Navigator.pop(context);
    }
  }

  Stream<QuerySnapshot> _getTrackingStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('blood_pressure_logs')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> _deleteEntry(String userId, String docId) async {
    await _db.collection('users').doc(userId).collection('blood_pressure_logs').doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.bloodPressureTrackingTitle)),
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
                  Text(AppLocalizations.of(context)!.bloodPressureProgress, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 24),
                  SizedBox(height: 200, child: _buildChart(docs)),
                  const SizedBox(height: 24),
                  const BannerAdWidget(),
                  const SizedBox(height: 24),
                ],
                Text(AppLocalizations.of(context)!.history, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 16),
                if (docs.isEmpty)
                  Center(child: Text(AppLocalizations.of(context)!.noRecordsYet, style: const TextStyle(color: Colors.grey)))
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
                          title: Text('${data['systolic']}/${data['diastolic']} mmHg', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(date)),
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
    List<FlSpot> sysSpots = [];
    List<FlSpot> diaSpots = [];
    for (int i = 0; i < reversedDocs.length; i++) {
      final data = reversedDocs[i].data() as Map<String, dynamic>;
      sysSpots.add(FlSpot(i.toDouble(), (data['systolic'] as int).toDouble()));
      diaSpots.add(FlSpot(i.toDouble(), (data['diastolic'] as int).toDouble()));
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: sysSpots,
            isCurved: true,
            color: Colors.redAccent,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
          LineChartBarData(
            spots: diaSpots,
            isCurved: true,
            color: Colors.blueAccent,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }

  void _showAddDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context)!.addNewMeasurement, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _systolicController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.systolic,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _diastolicController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.diastolic,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            CustomButton(text: AppLocalizations.of(context)!.save, onPressed: _addEntry),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
