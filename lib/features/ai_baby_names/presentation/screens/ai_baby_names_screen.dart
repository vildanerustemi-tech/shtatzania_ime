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
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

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
          SnackBar(
            content: Text('Gabim: ${controller.error}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      } else {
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
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          primary: kPrimary,
          surface: kWhite,
          background: kBackground,
        ),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Text(
            'Emrat AI',
            style: TextStyle(
              color: kTextDark,
              fontWeight: FontWeight.w900,
              fontSize: 28,
              letterSpacing: -1.0,
            ),
          ),
          centerTitle: false,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FavoriteNamesScreen()),
                ),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kPrimary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.bookmark_rounded, color: kPrimary, size: 24),
                ),
              ),
            ),
          ],
        ),
        body: Consumer<BabyNamesController>(
          builder: (context, controller, child) {
            if (controller.isLoading) {
              return _buildLoadingState();
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildSectionLabel('GJINIA'),
                  const SizedBox(height: 16),
                  _buildGenderSelector(),
                  const SizedBox(height: 32),
                  _buildSectionLabel('ORIGJINA'),
                  const SizedBox(height: 16),
                  _buildOriginSelector(),
                  const SizedBox(height: 32),
                  _buildSectionLabel('STILI I EMRIT'),
                  const SizedBox(height: 16),
                  _buildStyleSelector(),
                  const SizedBox(height: 32),
                  _buildSectionLabel('KUPTIMI I PREFERUAR'),
                  const SizedBox(height: 16),
                  _buildMeaningSelector(),
                  const SizedBox(height: 32),
                  _buildCoupleMatchingSection(),
                  const SizedBox(height: 48),
                  _buildGenerateButton(),
                  const SizedBox(height: 60),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gjej emrin perfekt',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 6),
        Text(
          'Zbuloni emra kuptimplotë me ndihmën e AI.',
          style: TextStyle(fontSize: 15, color: kTextGrey, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
    );
  }

  Widget _buildGenderSelector() {
    return Row(
      children: [
        _buildGenderOption('Djalë', 'djalë', Icons.male_rounded, const Color(0xFF42A5F5)),
        const SizedBox(width: 12),
        _buildGenderOption('Vajzë', 'vajzë', Icons.female_rounded, kPrimary),
        const SizedBox(width: 12),
        _buildGenderOption('Uniseks', 'uniseks', Icons.transgender_rounded, const Color(0xFF7E57C2)),
      ],
    );
  }

  Widget _buildGenderOption(String label, String value, IconData icon, Color color) {
    bool isSelected = _selectedGender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedGender = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : kWhite,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected ? color : Colors.black.withOpacity(0.05),
              width: 2,
            ),
            boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 8))] : [],
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : kTextGrey.withOpacity(0.5), size: 32),
              const SizedBox(height: 12),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: isSelected ? color : kTextGrey,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOriginSelector() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _origins.map((o) => _buildFilterChip(o, _selectedOrigin == o, () {
        setState(() => _selectedOrigin = o);
      })).toList(),
    );
  }

  Widget _buildStyleSelector() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _styles.map((s) => _buildFilterChip(s, _selectedStyle == s, () {
        setState(() => _selectedStyle = s);
      })).toList(),
    );
  }

  Widget _buildMeaningSelector() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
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
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap, {IconData? icon}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? kPrimary : kWhite,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isSelected ? kPrimary : Colors.black.withOpacity(0.05),
            width: 1.5,
          ),
          boxShadow: isSelected ? [BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))] : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: isSelected ? kWhite : kPrimary.withOpacity(0.6)),
              const SizedBox(width: 10),
            ],
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: isSelected ? kWhite : kTextDark,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoupleMatchingSection() {
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _showCoupleMatching = !_showCoupleMatching),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: kWhite,
              borderRadius: BorderRadius.circular(kCardRadius),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: kPrimary.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.people_alt_rounded, color: kPrimary),
                ),
                const SizedBox(width: 20),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Përshtatje për çiftin', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: kTextDark)),
                      SizedBox(height: 4),
                      Text('Bazuar në pëlqimet e të dyve', style: TextStyle(fontSize: 13, color: kTextGrey, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                Icon(_showCoupleMatching ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: kTextGrey),
              ],
            ),
          ),
        ),
        if (_showCoupleMatching) 
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(top: 20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: kWhite,
              borderRadius: BorderRadius.circular(kCardRadius),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              children: [
                _buildTextField(
                  controller: _motherPrefsController,
                  label: 'Emrat e preferuar të nënës',
                  hint: 'psh. Arba, Bora, Dea',
                  icon: Icons.female_rounded,
                  color: Colors.pink.shade300,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: _fatherPrefsController,
                  label: 'Emrat e preferuar të babait',
                  hint: 'psh. Drini, Luan, Genti',
                  icon: Icons.male_rounded,
                  color: Colors.blue.shade300,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required String hint, required IconData icon, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2)),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          style: const TextStyle(fontWeight: FontWeight.w600, color: kTextDark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
            filled: true,
            fillColor: kBackground,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
            prefixIcon: Icon(icon, color: color, size: 22),
            contentPadding: const EdgeInsets.all(20),
          ),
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
        onPressed: _generateNames,
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: kWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_awesome_rounded, color: kWhite, size: 24),
            SizedBox(width: 12),
            Text(
              'GJENERO EMRA ME AI',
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
          const CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
          const SizedBox(height: 32),
          const Text(
            'AI po kërkon emrat perfektë...',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Personalizimi sipas stilit tuaj',
            style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
