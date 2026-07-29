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
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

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
      pregnancyWeek: 0, 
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
          SnackBar(
            content: Text('Gabim: ${controller.error}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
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
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Personalizimi AI',
            style: TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5),
          ),
          centerTitle: true,
        ),
        body: Consumer<HospitalBagController>(
          builder: (context, controller, child) {
            if (controller.isLoading) {
              return _buildLoadingState();
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildOptionSection('LLOJI I LINDJES', _deliveryTypes, _deliveryType, (val) => setState(() => _deliveryType = val), Icons.auto_awesome_rounded),
                  const SizedBox(height: 24),
                  _buildOptionSection('GJINIA E BEBIT', _genders, _babyGender, (val) => setState(() => _babyGender = val), Icons.child_care_rounded),
                  const SizedBox(height: 24),
                  _buildOptionSection('STINA E LINDJES', _seasons, _season, (val) => setState(() => _season = val), Icons.wb_sunny_rounded),
                  const SizedBox(height: 24),
                  _buildOptionSection('QËNDRIMI NË SPITAL', _stays, _hospitalStay, (val) => setState(() => _hospitalStay = val), Icons.hotel_rounded),
                  const SizedBox(height: 48),
                  _buildGenerateButton(),
                  const SizedBox(height: 60),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Përgatitu për ditën e madhe',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 8),
        Text(
          'Na tregoni detajet që AI të krijojë listën perfekte për ju dhe bebin.',
          style: TextStyle(fontSize: 15, color: kTextGrey, fontWeight: FontWeight.w500, height: 1.4),
        ),
      ],
    );
  }

  Widget _buildOptionSection(String title, List<String> options, String selectedValue, Function(String) onSelect, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: kPrimary.withOpacity(0.7)),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: kPrimary, letterSpacing: 1.2),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: options.map((option) {
            bool isSelected = selectedValue == option;
            return GestureDetector(
              onTap: () => onSelect(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected ? kPrimary : kWhite,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: isSelected ? kPrimary : Colors.black.withOpacity(0.05),
                    width: 1.5,
                  ),
                  boxShadow: isSelected ? [
                    BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))
                  ] : [],
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: isSelected ? kWhite : kTextDark,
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
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: ElevatedButton(
        onPressed: _generateChecklist,
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: kWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_awesome_rounded, size: 24),
            SizedBox(width: 12),
            Text(
              'GJENERO LISTËN ME AI',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: kWhite,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: kPrimary.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10)),
              ],
            ),
            child: const CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
          ),
          const SizedBox(height: 40),
          const Text(
            'AI po përgatit listën...',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'Po analizojmë detajet tuaja për të krijuar\nnjë listë të sigurt dhe të plotë.',
            textAlign: TextAlign.center,
            style: TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
