import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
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

  String? _selectedGender;
  String? _selectedOrigin;
  String? _selectedStyle;
  final List<String> _selectedMeanings = [];

  final TextEditingController _motherPrefsController = TextEditingController();
  final TextEditingController _fatherPrefsController = TextEditingController();
  bool _showCoupleMatching = false;

  @override
  void dispose() {
    _motherPrefsController.dispose();
    _fatherPrefsController.dispose();
    super.dispose();
  }

  void _generateNames(AppLocalizations l10n) async {
    final controller = context.read<BabyNamesController>();

    await controller.generateNames(
      gender: _selectedGender ?? 'vajzë',
      language: l10n.localeName,
      style: _selectedStyle ?? 'Modern',
      origin: _selectedOrigin ?? 'Shqiptar',
      meanings: _selectedMeanings,
      motherPreferences: _motherPrefsController.text.isNotEmpty ? _motherPrefsController.text : null,
      fatherPreferences: _fatherPrefsController.text.isNotEmpty ? _fatherPrefsController.text : null,
    );

    if (mounted) {
      if (controller.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.errorGeneric(controller.error!)}'),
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
    final l10n = AppLocalizations.of(context)!;

    // Initialize defaults based on locale if not set
    _selectedGender ??= 'vajzë';
    _selectedOrigin ??= l10n.originAlbanian;
    _selectedStyle ??= l10n.styleModern;

    final List<String> origins = [
      l10n.originAlbanian,
      l10n.originEuropean,
      l10n.originArabic,
      l10n.originBiblical,
      l10n.originInternational
    ];

    final List<String> styles = [
      l10n.styleModern,
      l10n.styleTraditional,
      l10n.styleRare,
      l10n.styleShort,
      l10n.styleLuxurious,
      l10n.styleUnique
    ];

    final List<Map<String, dynamic>> meanings = [
      {'label': l10n.meaningLove, 'icon': Icons.favorite_rounded},
      {'label': l10n.meaningStrength, 'icon': Icons.fitness_center_rounded},
      {'label': l10n.meaningHope, 'icon': Icons.wb_sunny_rounded},
      {'label': l10n.meaningKnowledge, 'icon': Icons.auto_stories_rounded},
      {'label': l10n.meaningHappiness, 'icon': Icons.sentiment_very_satisfied_rounded},
      {'label': l10n.meaningNature, 'icon': Icons.eco_rounded},
      {'label': l10n.meaningFaith, 'icon': Icons.church_rounded},
    ];

    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          primary: kPrimary,
          surface: kWhite,
        ),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            l10n.aiBabyNames,
            style: const TextStyle(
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
              return _buildLoadingState(l10n);
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(l10n),
                  const SizedBox(height: 32),
                  _buildSectionLabel(l10n.genderLabel),
                  const SizedBox(height: 16),
                  _buildGenderSelector(l10n),
                  const SizedBox(height: 32),
                  _buildSectionLabel(l10n.originLabel),
                  const SizedBox(height: 16),
                  _buildOriginSelector(origins),
                  const SizedBox(height: 32),
                  _buildSectionLabel(l10n.styleLabel),
                  const SizedBox(height: 16),
                  _buildStyleSelector(styles),
                  const SizedBox(height: 32),
                  _buildSectionLabel(l10n.preferredMeaningLabel),
                  const SizedBox(height: 16),
                  _buildMeaningSelector(meanings),
                  const SizedBox(height: 32),
                  _buildCoupleMatchingSection(l10n),
                  const SizedBox(height: 48),
                  _buildGenerateButton(l10n),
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

  Widget _buildHeader(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.findPerfectName,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.discoverMeaningfulNames,
          style: const TextStyle(fontSize: 15, color: kTextGrey, fontWeight: FontWeight.w500),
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

  Widget _buildGenderSelector(AppLocalizations l10n) {
    return Row(
      children: [
        _buildGenderOption(l10n.boy, 'djalë', Icons.male_rounded, const Color(0xFF42A5F5)),
        const SizedBox(width: 12),
        _buildGenderOption(l10n.girl, 'vajzë', Icons.female_rounded, kPrimary),
        const SizedBox(width: 12),
        _buildGenderOption(l10n.unisex, 'uniseks', Icons.transgender_rounded, const Color(0xFF7E57C2)),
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

  Widget _buildOriginSelector(List<String> origins) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: origins.map((o) => _buildFilterChip(o, _selectedOrigin == o, () {
        setState(() => _selectedOrigin = o);
      })).toList(),
    );
  }

  Widget _buildStyleSelector(List<String> styles) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: styles.map((s) => _buildFilterChip(s, _selectedStyle == s, () {
        setState(() => _selectedStyle = s);
      })).toList(),
    );
  }

  Widget _buildMeaningSelector(List<Map<String, dynamic>> meanings) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: meanings.map((m) {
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

  Widget _buildCoupleMatchingSection(AppLocalizations l10n) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _showCoupleMatching = !_showCoupleMatching),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: kWhite,
              borderRadius: BorderRadius.circular(28.0),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.coupleMatching, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: kTextDark)),
                      const SizedBox(height: 4),
                      Text(l10n.basedOnBothLikes, style: const TextStyle(fontSize: 13, color: kTextGrey, fontWeight: FontWeight.w500)),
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
              borderRadius: BorderRadius.circular(28.0),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              children: [
                _buildTextField(
                  controller: _motherPrefsController,
                  label: l10n.motherFavNames,
                  hint: l10n.motherFavHint,
                  icon: Icons.female_rounded,
                  color: Colors.pink.shade300,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: _fatherPrefsController,
                  label: l10n.fatherFavNames,
                  hint: l10n.fatherFavHint,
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

  Widget _buildGenerateButton(AppLocalizations l10n) {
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
        onPressed: () => _generateNames(l10n),
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: kWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_awesome_rounded, color: kWhite, size: 24),
            const SizedBox(width: 12),
            Text(
              l10n.generateAiNamesBtn,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: kPrimary, strokeWidth: 3),
          const SizedBox(height: 32),
          Text(
            l10n.aiLookingForNames,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.customizingToStyle,
            style: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
