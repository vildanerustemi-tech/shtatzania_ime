import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class SymptomCheckerScreen extends StatefulWidget {
  const SymptomCheckerScreen({super.key});

  @override
  State<SymptomCheckerScreen> createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends State<SymptomCheckerScreen> {
  String? _selectedSymptomKey;

  final Map<String, Map<String, dynamic>> _symptomLogic = {
    'fever': {'icon': Icons.thermostat_rounded, 'color': Colors.redAccent},
    'cough': {'icon': Icons.air_rounded, 'color': Colors.blueAccent},
    'vomiting': {'icon': Icons.opacity_rounded, 'color': Colors.orangeAccent},
    'rash': {'icon': Icons.grain_rounded, 'color': Colors.pinkAccent},
  };

  String _getSymptomName(String key, AppLocalizations l10n) {
    switch (key) {
      case 'fever':
        return l10n.symptomFever;
      case 'cough':
        return l10n.symptomCough;
      case 'vomiting':
        return l10n.symptomVomiting;
      case 'rash':
        return l10n.symptomRash;
      default:
        return key;
    }
  }

  List<String> _getSymptomGuidance(String key, AppLocalizations l10n) {
    switch (key) {
      case 'fever':
        return [
          l10n.symptomFeverGuidance1,
          l10n.symptomFeverGuidance2,
          l10n.symptomFeverGuidance3,
        ];
      case 'cough':
        return [
          l10n.symptomCoughGuidance1,
          l10n.symptomCoughGuidance2,
          l10n.symptomCoughGuidance3,
        ];
      case 'vomiting':
        return [
          l10n.symptomVomitingGuidance1,
          l10n.symptomVomitingGuidance2,
          l10n.symptomVomitingGuidance3,
        ];
      case 'rash':
        return [l10n.symptomRashGuidance1, l10n.symptomRashGuidance2];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: Text(l10n.symptomCheckerTitle),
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
              _buildDisclaimer(l10n),
              const SizedBox(height: 32),
              SectionHeader(title: l10n.symptomCheckerWhatAilsBaby),
              const SizedBox(height: 16),
              _buildSymptomGrid(l10n),
              const SizedBox(height: 32),
              if (_selectedSymptomKey != null) _buildSmartGuidance(l10n),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDisclaimer(AppLocalizations l10n) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Colors.redAccent.withOpacity(0.05),
      child: Row(
        children: [
          const Icon(
            Icons.gpp_maybe_rounded,
            color: Colors.redAccent,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              l10n.symptomCheckerDisclaimer,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Colors.redAccent,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomGrid(AppLocalizations l10n) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: _symptomLogic.entries.map((e) {
        final isSelected = _selectedSymptomKey == e.key;
        final color = e.value['color'] as Color;
        final icon = e.value['icon'] as IconData;
        return PremiumCard(
          onTap: () {
            setState(() => _selectedSymptomKey = e.key);
          },
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 12),
              Text(
                _getSymptomName(e.key, l10n),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: isSelected ? color : BabyTheme.textPrimary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSmartGuidance(AppLocalizations l10n) {
    final key = _selectedSymptomKey!;
    final guidance = _getSymptomGuidance(key, l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n.symptomCheckerGuidanceFor(_getSymptomName(key, l10n)),
        ),
        const SizedBox(height: 16),
        ...guidance.map(_buildGuidelineItem),
      ],
    );
  }

  Widget _buildGuidelineItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: BabyTheme.success,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: BabyTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
