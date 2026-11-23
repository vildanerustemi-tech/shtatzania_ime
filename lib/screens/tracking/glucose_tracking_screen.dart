import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/widgets/custom_button.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class GlucoseTrackingScreen extends StatefulWidget {
  const GlucoseTrackingScreen({super.key});

  @override
  State<GlucoseTrackingScreen> createState() => _GlucoseTrackingScreenState();
}

class _GlucoseTrackingScreenState extends State<GlucoseTrackingScreen> {
  final _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final _valueController = TextEditingController();
  String _selectedUnit = 'mg/dL';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final unit = prefs.getString('glucose_unit');
    if (unit != null && mounted) {
      setState(() {
        _selectedUnit = unit;
      });
    }
  }

  Future<void> _saveUnit(String unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('glucose_unit', unit);
  }

  void _addEntry() async {
    final value = double.tryParse(_valueController.text);
    if (value == null) return;

    final userId = _authService.currentUser?.uid;
    if (userId != null) {
      final userRef = _db.collection('users').doc(userId);
      await userRef.set({'lastActive': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      await userRef.collection('glucose_logs').add({
        'value': value,
        'unit': _selectedUnit,
        'timestamp': FieldValue.serverTimestamp(),
      });
      _valueController.clear();
      if (mounted) Navigator.pop(context);
    }
  }

  Stream<QuerySnapshot> _getTrackingStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('glucose_logs')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> _deleteEntry(String userId, String docId) async {
    await _db.collection('users').doc(userId).collection('glucose_logs').doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = l10n.localeName;
    final userId = _authService.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.glucoseTrackingTitle)),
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
                  Text(l10n.glucoseProgress, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
                      final data = docs[index].data() as Map<String, dynamic>?;
                      if (data == null) return const SizedBox.shrink();

                      final date = (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: ListTile(
                          title: Text('${data['value']} ${data['unit']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(DateFormat('dd/MM/yyyy HH:mm', locale).format(date)),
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
        onPressed: () => _showAddDialog(l10n),
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildChart(List<QueryDocumentSnapshot> docs) {
    final reversedDocs = docs.reversed.toList();
    List<FlSpot> spots = [];
    for (int i = 0; i < reversedDocs.length; i++) {
      final data = reversedDocs[i].data() as Map<String, dynamic>?;
      if (data != null && data['value'] != null) {
        final val = (data['value'] as num).toDouble();
        spots.add(FlSpot(i.toDouble(), val));
      }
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
            color: Colors.orange,
            barWidth: 4,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(show: true, color: Colors.orange.withOpacity(0.1)),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.addNewMeasurement, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _valueController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.glucoseLevel,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  DropdownButton<String>(
                    value: _selectedUnit,
                    items: ['mg/dL', 'mmol/L'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedUnit = val);
                        setModalState(() {});
                        _saveUnit(val);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),
              CustomButton(text: l10n.ruaj, onPressed: _addEntry),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
