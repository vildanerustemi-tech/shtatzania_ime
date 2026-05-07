import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:moja_bremenost/services/auth_service.dart';
import 'package:moja_bremenost/services/firestore_service.dart';
import 'package:moja_bremenost/services/pregnancy_calculator.dart';
import 'package:moja_bremenost/services/ad_service.dart';
import 'package:moja_bremenost/widgets/custom_button.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';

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
            const SnackBar(content: Text('Податоците се зачувани успешно!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Грешка: ${e.toString()}')),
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
        title: const Text('Калкулатор за бременост'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Пресметајте ја гестациската возраст',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Изберете го првиот ден од вашата последна менструација.',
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
                      color: Colors.black.withOpacity(0.02),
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
                          ? 'Изберете датум'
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
              text: 'Зачувај податоци',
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
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'Денес сте во:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          Text(
            'Недела ${result.week},  Ден ${result.day}',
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
            'Очекуван датум на породување:',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('dd MMMM yyyy', 'mk').format(result.dueDate),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
