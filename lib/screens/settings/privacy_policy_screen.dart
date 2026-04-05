import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privatësia'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Privatësia'),
            _buildSectionText(
                'Ne e respektojmë privatësinë tuaj. Ky aplikacion është krijuar për të ofruar informacion dhe mjete ndihmëse gjatë shtatzënisë.'),
            const SizedBox(height: 20),
            _buildSectionTitle('Çfarë të dhënash mund të ruhen'),
            _buildSectionText('• Java e shtatzanisë'),
            _buildSectionText('• Data e fundit e menstruacioneve'),
            _buildSectionText(
                '• Të dhëna të futura nga përdoruesja si pesha, shënime dhe kujtesa'),
            const SizedBox(height: 20),
            _buildSectionTitle('Si përdoren këto të dhëna'),
            _buildSectionText(
                'Këto të dhëna përdoren vetëm për funksionimin e aplikacionit dhe për të përmirësuar përvojën e përdorueses.'),
            const SizedBox(height: 20),
            _buildSectionTitle('Ndarja e të dhënave'),
            _buildSectionText(
                'Ne nuk i shesim dhe nuk i ndajmë të dhënat tuaja personale me palë të treta, përveç rasteve kur kjo kërkohet nga ligji ose nga shërbime teknike të nevojshme për funksionimin e aplikacionit.'),
            const SizedBox(height: 20),
            _buildSectionTitle('Siguria'),
            _buildSectionText(
                'Ne marrim masa të arsyeshme për të mbrojtur informacionin tuaj.'),
            const SizedBox(height: 20),
            _buildSectionTitle('Kujdes'),
            _buildSectionText(
                'Ky aplikacion nuk zëvendëson këshillën e mjekut. Për çdo shqetësim shëndetësor, konsultohuni me një profesionist.'),
            const SizedBox(height: 20),
            _buildSectionTitle('Kontakti'),
            _buildSectionText(
                'Për pyetje rreth privatësisë, përdoruesja mund të kontaktojë zhvilluesin.'),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildSectionText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        color: Colors.grey[800],
        height: 1.5,
      ),
    );
  }
}
