import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final List<ChecklistItem> _items = [
    ChecklistItem(key: 'first_visit'),
    ChecklistItem(key: 'daily_vitamins'),
    ChecklistItem(key: 'water_intake'),
    ChecklistItem(key: 'baby_clothes'),
    ChecklistItem(key: 'hospital_bag'),
    ChecklistItem(key: 'birth_course'),
    ChecklistItem(key: 'choose_name'),
  ];

  String _getTranslatedTitle(String key, AppLocalizations l10n) {
    switch (key) {
      case 'first_visit':
        return l10n.checklistFirstVisit;
      case 'daily_vitamins':
        return l10n.checklistDailyVitamins;
      case 'water_intake':
        return l10n.checklistWaterIntake;
      case 'baby_clothes':
        return l10n.checklistBabyClothes;
      case 'hospital_bag':
        return l10n.checklistHospitalBag;
      case 'birth_course':
        return l10n.checklistBirthCourse;
      case 'choose_name':
        return l10n.checklistChooseName;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.checklist),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(24.0),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: CheckboxListTile(
                    value: item.isDone,
                    onChanged: (val) {
                      setState(() {
                        item.isDone = val ?? false;
                      });
                      if (item.isDone) {
                        AdService().showInterstitialIfReady();
                      }
                    },
                    title: Text(
                      _getTranslatedTitle(item.key, l10n),
                      style: TextStyle(
                        decoration: item.isDone ? TextDecoration.lineThrough : null,
                        color: item.isDone ? Colors.grey : AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    activeColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                );
              },
            ),
          ),
          const SafeArea(child: BannerAdWidget()),
        ],
      ),
    );
  }
}

class ChecklistItem {
  final String key;
  bool isDone;

  ChecklistItem({required this.key, this.isDone = false});
}
