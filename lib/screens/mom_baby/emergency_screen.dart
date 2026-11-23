import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  bool _english(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en';

  String _t(BuildContext context, String sq, String en) =>
      _english(context) ? en : sq;

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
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
          title: Text(_t(context, 'Emergjenca', 'Emergency')),
          backgroundColor: Colors.redAccent.withOpacity(0.05),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEmergencyHeader(context),
              const SizedBox(height: 32),
              SectionHeader(title: _t(context, 'Veprime të Shpejta', 'Quick Actions')),
              const SizedBox(height: 16),
              _buildCallCard(
                title: _t(context, 'Ambulanca', 'Ambulance'),
                number: '127',
                icon: Icons.emergency_rounded,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              _buildCallCard(
                title: _t(context, 'Policia', 'Police'),
                number: '129',
                icon: Icons.local_police_rounded,
                color: Colors.blueAccent,
              ),
              const SizedBox(height: 32),
              SectionHeader(title: _t(context, 'Kontaktet e Mia', 'My Contacts')),
              const SizedBox(height: 16),
              _buildCallCard(
                title: _t(context, 'Pediatri', 'Pediatrician'),
                number: '+35569000000',
                icon: Icons.medical_services_rounded,
                color: BabyTheme.primary,
              ),
              const SizedBox(height: 32),
              SectionHeader(title: _t(context, 'Shënime Mjekësore', 'Medical Notes')),
              const SizedBox(height: 16),
              _buildMedicalNotesCard(context),
              const SizedBox(height: 32),
              _buildInstructionsCard(context),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 48),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t(context, 'Ndihma e Shpejtë', 'Emergency Assistance'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.redAccent),
                ),
                const SizedBox(height: 4),
                Text(
                  _t(context,
                      'Në rast rreziku për jetën, thirrni menjëherë 127.',
                      'In a life-threatening emergency, call 127 immediately.'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
                Text(number, style: const TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const Icon(Icons.call_rounded, color: Colors.green, size: 28),
        ],
      ),
    );
  }

  Widget _buildMedicalNotesCard(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_t(context, 'Grupi i Gjakut: A Rh+', 'Blood Type: A Rh+'),
              style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(_t(context, 'Alergjitë: Penicilinë', 'Allergies: Penicillin'),
              style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.redAccent)),
          const SizedBox(height: 8),
          Text(_t(context, 'Pesha e fundit: 6.5 kg', 'Latest Weight: 6.5 kg'),
              style: const TextStyle(color: BabyTheme.textSecondary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildInstructionsCard(BuildContext context) {
    return PremiumCard(
      color: Colors.grey.shade50,
      shadow: [],
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_t(context, 'Udhëzime në rast Urgjence', 'Emergency Instructions'),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 16),
          Text(_t(context, '1. Ruani qetësinë.', '1. Stay calm.'),
              style: const TextStyle(height: 1.5)),
          Text(_t(context, '2. Verifikoni vetëdijen dhe frymëmarrjen e bebes.',
              '2. Check whether the baby is responsive and breathing.'),
              style: const TextStyle(height: 1.5)),
          Text(_t(context, '3. Nëse nuk merr frymë, filloni CPR (nëse dini).',
              '3. If the baby is not breathing, begin CPR if you are trained.'),
              style: const TextStyle(height: 1.5)),
          Text(_t(context, '4. Jepni adresën e saktë operatorit të ndihmës.',
              '4. Give the emergency operator your exact address.'),
              style: const TextStyle(height: 1.5)),
        ],
      ),
    );
  }
}
