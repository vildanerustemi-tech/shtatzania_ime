import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: const Text('Emergjenca'),
          backgroundColor: Colors.redAccent.withOpacity(0.05),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEmergencyHeader(),
              const SizedBox(height: 32),
              const SectionHeader(title: 'Veprime të Shpejta'),
              const SizedBox(height: 16),
              _buildCallCard(
                title: 'Ambulanca',
                number: '127',
                icon: Icons.emergency_rounded,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              _buildCallCard(
                title: 'Policia',
                number: '129',
                icon: Icons.local_police_rounded,
                color: Colors.blueAccent,
              ),
              const SizedBox(height: 32),
              const SectionHeader(title: 'Kontaktet e Mia'),
              const SizedBox(height: 16),
              _buildCallCard(
                title: 'Pediatri',
                number: '+35569000000',
                icon: Icons.medical_services_rounded,
                color: BabyTheme.primary,
              ),
              const SizedBox(height: 32),
              const SectionHeader(title: 'Shënime Mjekësore'),
              const SizedBox(height: 16),
              _buildMedicalNotesCard(),
              const SizedBox(height: 32),
              _buildInstructionsCard(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 48),
          SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ndihma e Shpejtë',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.redAccent),
                ),
                SizedBox(height: 4),
                Text(
                  'Në rast rreziku për jetën, thirrni menjëherë 127.',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallCard({required String title, required String number, required IconData icon, required Color color}) {
    return PremiumCard(
      onTap: () => _makePhoneCall(number),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                Text(number, style: TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const Icon(Icons.call_rounded, color: Colors.green, size: 28),
        ],
      ),
    );
  }

  Widget _buildMedicalNotesCard() {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Grupi i Gjakut: A Rh+', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('Alergjitë: Penicilinë', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.redAccent)),
          const SizedBox(height: 8),
          Text('Pesha e fundit: 6.5 kg', style: TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildInstructionsCard() {
    return PremiumCard(
      color: Colors.grey.shade50,
      shadow: [],
      padding: const EdgeInsets.all(24),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Udhëzime në rast Urgjence', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          SizedBox(height: 16),
          Text('1. Ruani qetësinë.', style: TextStyle(height: 1.5)),
          Text('2. Verifikoni vetëdijen dhe frymëmarrjen e bebes.', style: TextStyle(height: 1.5)),
          Text('3. Nëse nuk merr frymë, filloni CPR (nëse dini).', style: TextStyle(height: 1.5)),
          Text('4. Jepni adresën e saktë operatorit të ndihmës.', style: TextStyle(height: 1.5)),
        ],
      ),
    );
  }
}
