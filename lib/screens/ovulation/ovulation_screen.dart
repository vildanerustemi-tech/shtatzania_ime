import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class OvulationScreen extends StatefulWidget {
  const OvulationScreen({super.key});

  @override
  State<OvulationScreen> createState() => _OvulationScreenState();
}

class _OvulationScreenState extends State<OvulationScreen> {
  @override
  void initState() {
    super.initState();
    _loadSavedDate();
  }

  Future<void> _loadSavedDate() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString('ovulation_last_period_date');

    if (savedDate == null) return;

    final date = DateTime.tryParse(savedDate);
    if (date == null || !mounted) return;

    setState(() {
      _lastPeriodDate = date;
    });
  }

  DateTime? _lastPeriodDate;
  final TextEditingController _cycleLengthController = TextEditingController(text: '28');

  DateTime? _ovulationDate;
  DateTime? _fertileWindowStart;
  DateTime? _fertileWindowEnd;

  void _calculate() {
    if (_lastPeriodDate == null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.ovulationSelectDateError)),
      );
      return;
    }

    final int cycleLength = int.tryParse(_cycleLengthController.text) ?? 28;

    setState(() {
      // Ovulation day = cycle length - 14 days after the first day of last period
      _ovulationDate = _lastPeriodDate!.add(Duration(days: cycleLength - 14));

      // Fertile window = 5 days before ovulation + ovulation day
      _fertileWindowStart = _ovulationDate!.subtract(const Duration(days: 5));
      _fertileWindowEnd = _ovulationDate;
    });
  }

  Future<void> _reset() async {
    setState(() {
      _lastPeriodDate = null;
      _cycleLengthController.text = '28';
      _ovulationDate = null;
      _fertileWindowStart = null;
      _fertileWindowEnd = null;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('ovulation_last_period_date');
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _lastPeriodDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 120)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFE8A0BF),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _lastPeriodDate) {
      setState(() {
        _lastPeriodDate = picked;
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'ovulation_last_period_date',
        picked.toIso8601String(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = l10n.localeName;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: Text(l10n.ovulation),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF7A5C58),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInputCard(l10n, locale),
            const SizedBox(height: 24),
            _buildActionButtons(l10n),
            const SizedBox(height: 24),
            const BannerAdWidget(),
            if (_ovulationDate != null) ...[
              const SizedBox(height: 24),
              _buildResultsSection(l10n, locale),
            ],
            const SizedBox(height: 32),
            _buildHelperText(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard(AppLocalizations l10n, String locale) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE8A0BF).withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.ovulationCycleDetails,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF7A5C58)),
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: () => _selectDate(context),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF8F5),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFFE8A0BF).withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Color(0xFFE8A0BF), size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.ovulationLastPeriod, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(
                          _lastPeriodDate == null
                              ? l10n.selectDate
                              : DateFormat('dd MMMM, yyyy', locale).format(_lastPeriodDate!),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF7A5C58)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.ovulationCycleLength, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 8),
          TextField(
            controller: _cycleLengthController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFFDF8F5),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: const Color(0xFFE8A0BF).withOpacity(0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: const Color(0xFFE8A0BF).withOpacity(0.2)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _calculate,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE8A0BF),
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 0,
            ),
            child: Text(l10n.ovulationCalculate, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: _reset,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 56),
              side: const BorderSide(color: Color(0xFFE8A0BF)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: Text(l10n.ovulationReset, style: const TextStyle(color: Color(0xFFE8A0BF))),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsSection(AppLocalizations l10n, String locale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.ovulationResults,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF7A5C58)),
        ),
        const SizedBox(height: 16),
        _buildResultCard(
          l10n.ovulationPredicted,
          DateFormat('dd MMMM, yyyy', locale).format(_ovulationDate!),
          Icons.favorite,
          const Color(0xFFE8A0BF),
        ),
        const SizedBox(height: 12),
        _buildResultCard(
          l10n.ovulationFertileWindow,
          '${DateFormat('dd', locale).format(_fertileWindowStart!)} - ${DateFormat('dd MMMM', locale).format(_fertileWindowEnd!)}',
          Icons.wb_sunny_outlined,
          const Color(0xFFF9D5A7),
        ),
        const SizedBox(height: 12),
        _buildResultCard(
          l10n.ovulationBestDays,
          '${DateFormat('dd', locale).format(_fertileWindowStart!.add(const Duration(days: 3)))} - ${DateFormat('dd MMMM', locale).format(_fertileWindowEnd!)}',
          Icons.star_outline,
          const Color(0xFF91C483),
        ),
      ],
    );
  }

  Widget _buildResultCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text(
                  value,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF7A5C58)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelperText(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          l10n.ovulationDisclaimer,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
        ),
      ),
    );
  }
}
