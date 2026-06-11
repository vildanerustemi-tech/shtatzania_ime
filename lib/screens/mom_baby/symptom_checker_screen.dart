import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';

class SymptomCheckerScreen extends StatefulWidget {
  const SymptomCheckerScreen({super.key});

  @override
  State<SymptomCheckerScreen> createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends State<SymptomCheckerScreen> {
  final AdService _adService = AdService();
  String? _selectedSymptom;

  final Map<String, Map<String, dynamic>> _symptomLogic = {
    'Temperaturë': {
      'icon': Icons.thermostat_rounded,
      'color': Colors.redAccent,
      'guidance': [
        'Nëse bebi është nën 3 muaj dhe ka mbi 38°C, kontaktoni mjekun menjëherë.',
        'Për bebet mbi 6 muaj, temperatura deri në 39°C mund të trajtohet me lëngje dhe pushim nëse bebi është aktiv.',
        'Mos përdorni aspirinë. Përdorni vetëm paracetamol/ibuprofen pas konsultës me mjekun.'
      ],
    },
    'Kollë': {
      'icon': Icons.air_rounded,
      'color': Colors.blueAccent,
      'guidance': [
        'Përdorni lagështues ajri në dhomë.',
        'Pastroni rrugët e frymëmarrjes me ujë fiziologjik.',
        'Nëse kolla tingëllon si "leje" (barking), mund të jetë krup.'
      ],
    },
    'Vjellje': {
      'icon': Icons.opacity_rounded,
      'color': Colors.orangeAccent,
      'guidance': [
        'Ofroni shpesh sasi të vogla qumështi ose solucione hidratuese.',
        'Monitoroni numrin e pelenave të lagura.',
        'Ndaloni ushqimet e ngurta përkohësisht.'
      ],
    },
    'Skuqje (Rash)': {
      'icon': Icons.grain_rounded,
      'color': Colors.pinkAccent,
      'guidance': [
        'Skuqja e zakonshme e pelenave kërkon ekspozim ndaj ajrit dhe krem mbrojtës.',
        'Nëse skuqja shoqërohet me ethe, konsultohuni me pediatrin.',
      ],
    }
  };

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: const Text('Kontrolluesi i Simptomave'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDisclaimer(),
              const SizedBox(height: 32),
              const SectionHeader(title: 'Çfarë po shqetëson bebin?'),
              const SizedBox(height: 16),
              _buildSymptomGrid(),
              const SizedBox(height: 32),
              if (_selectedSymptom != null) _buildSmartGuidance(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDisclaimer() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Colors.redAccent.withOpacity(0.05),
      child: const Row(
        children: [
          Icon(Icons.gpp_maybe_rounded, color: Colors.redAccent, size: 32),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'KY MJET NUK JEP DIAGNOZË. Informacioni është vetëm për qëllime edukative. Në raste serioze, kontaktoni mjekun tuaj.',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.redAccent, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: _symptomLogic.entries.map((e) {
        final bool isSelected = _selectedSymptom == e.key;
        return PremiumCard(
          onTap: () {
            setState(() => _selectedSymptom = e.key);
            _adService.showInterstitial();
          },
          color: isSelected ? e.value['color'].withOpacity(0.1) : Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(e.value['icon'], color: e.value['color'], size: 28),
              const SizedBox(height: 12),
              Text(e.key, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: isSelected ? e.value['color'] : BabyTheme.textPrimary)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSmartGuidance() {
    final data = _symptomLogic[_selectedSymptom]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Udhëzime për $_selectedSymptom'),
        const SizedBox(height: 16),
        ...List.generate(data['guidance'].length, (index) => _buildGuidelineItem(data['guidance'][index])),
      ],
    );
  }

  Widget _buildGuidelineItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded, color: BabyTheme.success, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w600, color: BabyTheme.textPrimary))),
        ],
      ),
    );
  }
}
