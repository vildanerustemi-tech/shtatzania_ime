import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/firestore_service.dart';
import 'package:shtatzania_ime_new/services/pregnancy_calculator.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/custom_button.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  DateTime? _selectedDate;
  bool _isLoading = false;
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 280)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      // Show interstitial ad after calculating (selecting date)
      AdService().showInterstitialAd();
    }
  }

  void _saveLMP() async {
    if (_selectedDate == null) return;

    final result = PregnancyCalculator.calculate(_selectedDate!);

    setState(() => _isLoading = true);
    try {
      final user = _authService.currentUser;
      if (user != null) {
        // Updated call to pass calculated results
        await _firestoreService.updateUserLMP(
          user.uid, 
          _selectedDate!, 
          result.dueDate, 
          result.week
        );
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Të dhënat u ruajtën me sukses!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gabim: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    PregnancyResult? result;
    if (_selectedDate != null) {
      result = PregnancyCalculator.calculate(_selectedDate!);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulatori i Shtatzanisë'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Llogaritni moshën e shtatzanisë',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Zgjidhni ditën e parë të periodave tuaja të fundit.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),
            const BannerAdWidget(),
            const SizedBox(height: 24),
            InkWell(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey[200]!),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 16),
                    Text(
                      _selectedDate == null
                          ? 'Zgjidhni datën'
                          : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                      style: TextStyle(
                        fontSize: 16,
                        color: _selectedDate == null ? Colors.grey : Colors.black,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
            ),
            if (result != null) ...[
              const SizedBox(height: 40),
              _buildResultCard(result),
            ],
            const SizedBox(height: 48),
            CustomButton(
              text: 'Ruaj të dhënat',
              isLoading: _isLoading,
              onPressed: _selectedDate != null ? _saveLMP : () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(PregnancyResult result) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'Sot jeni në:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          Text(
            'Java ${result.week}, Dita ${result.day}',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 20),
          const Text(
            'Data e pritshme e lindjes:',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('dd MMMM yyyy', 'sq').format(result.dueDate),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
