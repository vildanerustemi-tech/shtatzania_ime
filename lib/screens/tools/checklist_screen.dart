import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final List<ChecklistItem> _items = [
    ChecklistItem(title: 'Vizita e parë te mjeku'),
    ChecklistItem(title: 'Marrja e vitaminave ditore'),
    ChecklistItem(title: 'Konsumimi i mjaftueshëm i ujit'),
    ChecklistItem(title: 'Blerja e rrobave për bebe'),
    ChecklistItem(title: 'Përgatitja e çantës së lindjes'),
    ChecklistItem(title: 'Regjistrimi në kursin e lindjes'),
    ChecklistItem(title: 'Zgjedhja e emrit'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Checklist'),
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
                      item.title,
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
  final String title;
  bool isDone;

  ChecklistItem({required this.title, this.isDone = false});
}
