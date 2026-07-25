import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/hospital_bag_controller.dart';
import 'hospital_bag_main_screen.dart';

class HospitalBagOnboardingScreen extends StatefulWidget {
  const HospitalBagOnboardingScreen({super.key});

  @override
  State<HospitalBagOnboardingScreen> createState() => _HospitalBagOnboardingScreenState();
}

class _HospitalBagOnboardingScreenState extends State<HospitalBagOnboardingScreen> {
  String _deliveryType = 'Lindje Natyrale';
  String _babyGender = 'E panjohur';
  String _season = 'Pranverë';
  String _hospitalStay = 'Qëndrim i shkurtër';

  final List<String> _deliveryTypes = ['Lindje Natyrale', 'C-Section', 'Nuk është vendosur'];
  final List<String> _genders = ['Djalë', 'Vajzë', 'E panjohur'];
  final List<String> _seasons = ['Pranverë', 'Verë', 'Vjeshtë', 'Dimër'];
  final List<String> _stays = ['Qëndrim i shkurtër', 'Qëndrim i gjatë'];

  void _generateChecklist() async {
    final controller = context.read<HospitalBagController>();
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) return;

    await controller.generateChecklist(
      pregnancyWeek: 0, // Should be fetched from user state in real usage
      deliveryType: _deliveryType,
      season: _season,
      babyGender: _babyGender,
      hospitalStay: _hospitalStay,
      language: 'sq',
      userId: userId,
    );

    if (mounted) {
      if (controller.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gabim: ${controller.error}')),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HospitalBagMainScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Përgatitja e Çantës')),
      body: Consumer<HospitalBagController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return _buildLoadingState();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 32),
                _buildOptionGroup('Lloji i Lindjes', _deliveryTypes, _deliveryType, (val) => setState(() => _deliveryType = val)),
                const SizedBox(height: 24),
                _buildOptionGroup('Gjinia e Bebit', _genders, _babyGender, (val) => setState(() => _babyGender = val)),
                const SizedBox(height: 24),
                _buildOptionGroup('Stina e Lindjes', _seasons, _season, (val) => setState(() => _season = val)),
                const SizedBox(height: 24),
                _buildOptionGroup('Qëndrimi në Spital', _stays, _hospitalStay, (val) => setState(() => _hospitalStay = val)),
                const SizedBox(height: 48),
                _buildGenerateButton(),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Personalizo Çantën Tënde',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: BabyTheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'AI do të gjenerojë një listë të përshtatur sipas nevojave tuaja',
          style: TextStyle(fontSize: 16, color: BabyTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildOptionGroup(String title, List<String> options, String selectedValue, Function(String) onSelect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: options.map((option) {
            bool isSelected = selectedValue == option;
            return GestureDetector(
              onTap: () => onSelect(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? BabyTheme.primary : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: isSelected ? BabyTheme.primary : Colors.grey.shade200),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return ElevatedButton(
      onPressed: _generateChecklist,
      style: ElevatedButton.styleFrom(
        backgroundColor: BabyTheme.primary,
        minimumSize: const Size(double.infinity, 64),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      child: const Text(
        'GJENERO LISTËN ME AI',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: BabyTheme.primary),
          const SizedBox(height: 24),
          Text(
            'AI po krijon listën tënde...',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BabyTheme.primary),
          ),
        ],
      ),
    );
  }
}
