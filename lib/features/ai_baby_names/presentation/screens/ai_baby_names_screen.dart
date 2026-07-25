import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/baby_names_controller.dart';
import 'name_discovery_screen.dart';
import 'favorite_names_screen.dart';

class AIBabyNamesScreen extends StatefulWidget {
  const AIBabyNamesScreen({super.key});

  @override
  State<AIBabyNamesScreen> createState() => _AIBabyNamesScreenState();
}

class _AIBabyNamesScreenState extends State<AIBabyNamesScreen> {
  String _selectedGender = 'vajzë';
  String _selectedOrigin = 'Shqiptar';
  String _selectedStyle = 'Modern';
  final List<String> _selectedMeanings = [];
  
  final TextEditingController _motherPrefsController = TextEditingController();
  final TextEditingController _fatherPrefsController = TextEditingController();
  bool _showCoupleMatching = false;

  final List<String> _origins = ['Shqiptar', 'Europian', 'Arab', 'Biblik', 'Ndërkombëtar'];
  final List<String> _styles = ['Modern', 'Tradicional', 'I rrallë', 'I shkurtër', 'Luksoz', 'Unik'];
  final List<Map<String, dynamic>> _meanings = [
    {'label': 'Dashuri', 'icon': Icons.favorite_rounded},
    {'label': 'Forcë', 'icon': Icons.fitness_center_rounded},
    {'label': 'Shpresë', 'icon': Icons.wb_sunny_rounded},
    {'label': 'Dituri', 'icon': Icons.auto_stories_rounded},
    {'label': 'Lumturi', 'icon': Icons.sentiment_very_satisfied_rounded},
    {'label': 'Natyrë', 'icon': Icons.eco_rounded},
    {'label': 'Besim', 'icon': Icons.church_rounded},
  ];

  @override
  void dispose() {
    _motherPrefsController.dispose();
    _fatherPrefsController.dispose();
    super.dispose();
  }

  void _generateNames() async {
    final controller = context.read<BabyNamesController>();
    
    await controller.generateNames(
      gender: _selectedGender,
      language: 'sq',
      style: _selectedStyle,
      origin: _selectedOrigin,
      meanings: _selectedMeanings,
      motherPreferences: _motherPrefsController.text.isNotEmpty ? _motherPrefsController.text : null,
      fatherPreferences: _fatherPrefsController.text.isNotEmpty ? _fatherPrefsController.text : null,
    );

    if (mounted) {
      if (controller.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gabim: ${controller.error}')),
        );
      } else {
        // Show Interstitial Ad after completed action
        AdService().showInterstitialAd();
        
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NameDiscoveryScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Emra Bebe'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const FavoriteNamesScreen()),
            ),
            icon: const Icon(Icons.bookmark_rounded),
          ),
        ],
      ),
      body: Consumer<BabyNamesController>(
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
                _buildGenderSelector(),
                const SizedBox(height: 24),
                _buildOriginSelector(),
                const SizedBox(height: 24),
                _buildStyleSelector(),
                const SizedBox(height: 24),
                _buildMeaningSelector(),
                const SizedBox(height: 32),
                _buildCoupleMatchingToggle(),
                if (_showCoupleMatching) _buildCoupleMatchingInputs(),
                const SizedBox(height: 48),
                _buildGenerateButton(),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gjej emrin perfekt',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: BabyTheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Zbuloni emra kuptimplotë me ndihmën e Inteligjencës Artificiale',
          style: TextStyle(fontSize: 16, color: BabyTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildGenderSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Gjinia'),
        Row(
          children: [
            _buildGenderOption('Djalë', 'djalë', Icons.male_rounded, Colors.blue),
            const SizedBox(width: 12),
            _buildGenderOption('Vajzë', 'vajzë', Icons.female_rounded, Colors.pink),
            const SizedBox(width: 12),
            _buildGenderOption('Uniseks', 'uniseks', Icons.transgender_rounded, Colors.purple),
          ],
        ),
      ],
    );
  }

  Widget _buildGenderOption(String label, String value, IconData icon, Color color) {
    bool isSelected = _selectedGender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedGender = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade200,
              width: 2,
            ),
            boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: 10)] : [],
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : Colors.grey, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? color : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOriginSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Origjina'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _origins.map((o) => _buildFilterChip(o, _selectedOrigin == o, () {
            setState(() => _selectedOrigin = o);
          })).toList(),
        ),
      ],
    );
  }

  Widget _buildStyleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Stili'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _styles.map((s) => _buildFilterChip(s, _selectedStyle == s, () {
            setState(() => _selectedStyle = s);
          })).toList(),
        ),
      ],
    );
  }

  Widget _buildMeaningSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Kuptimi preferuar'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _meanings.map((m) {
            bool isSelected = _selectedMeanings.contains(m['label']);
            return _buildFilterChip(
              m['label'],
              isSelected,
              () {
                setState(() {
                  if (isSelected) {
                    _selectedMeanings.remove(m['label']);
                  } else {
                    _selectedMeanings.add(m['label']);
                  }
                });
              },
              icon: m['icon'],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap, {IconData? icon}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? BabyTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? BabyTheme.primary : Colors.grey.shade200,
          ),
          boxShadow: isSelected ? [BoxShadow(color: BabyTheme.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.grey),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.black87,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoupleMatchingToggle() {
    return GestureDetector(
      onTap: () => setState(() => _showCoupleMatching = !_showCoupleMatching),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: BabyTheme.primary.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.people_alt_rounded, color: BabyTheme.primary),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Përshtatje për çiftin', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('Gjeni emra bazuar në pëlqimet e të dyve', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            Icon(_showCoupleMatching ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildCoupleMatchingInputs() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          TextField(
            controller: _motherPrefsController,
            decoration: InputDecoration(
              labelText: 'Emrat e preferuar të nënës',
              hintText: 'psh. Arba, Bora, Dea',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              prefixIcon: const Icon(Icons.female, color: Colors.pink),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _fatherPrefsController,
            decoration: InputDecoration(
              labelText: 'Emrat e preferuar të babait',
              hintText: 'psh. Drini, Luan, Genti',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              prefixIcon: const Icon(Icons.male, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenerateButton() {
    return ElevatedButton(
      onPressed: _generateNames,
      style: ElevatedButton.styleFrom(
        backgroundColor: BabyTheme.primary,
        minimumSize: const Size(double.infinity, 64),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 8,
        shadowColor: BabyTheme.primary.withOpacity(0.4),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome_rounded, color: Colors.white),
          SizedBox(width: 12),
          Text(
            'GJENERO EMRA ME AI',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.2),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: BabyTheme.primary),
          const SizedBox(height: 24),
          const Text(
            'AI po kërkon emrat perfektë...',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BabyTheme.primary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kjo mund të zgjasë pak sekonda',
            style: TextStyle(color: BabyTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
