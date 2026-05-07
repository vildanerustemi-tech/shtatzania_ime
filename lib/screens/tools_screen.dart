import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';
import 'package:moja_bremenost/services/ad_service.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> tools = [
      {'title': 'Развој на бебето', 'icon': 'baby', 'route': '/baby'},
      {'title': 'Музика', 'icon': 'music', 'route': '/music'},
      {'title': 'Витамини', 'icon': 'vitamins', 'route': '/vitamins'},
      {'title': 'Вежби', 'icon': 'exercise', 'route': '/exercises'},
      {'title': 'Чек листа', 'icon': 'checklist', 'route': '/checklist'},
      {'title': 'Исхрана', 'icon': 'food', 'route': '/nutrition'},
      {'title': 'Симптоми', 'icon': 'symptoms', 'route': '/symptoms'},
      {'title': 'Контроли', 'icon': 'checkups', 'route': '/calendar'},
      {'title': 'Имиња за бебиња', 'icon': 'baby_names', 'route': '/baby-names'},
      {'title': 'Потсетници', 'icon': 'reminder', 'route': '/reminders'},
      {'title': 'Бебешки движења', 'icon': 'kick_counter', 'route': '/kick-counter'},
      {'title': 'Глукоза', 'icon': 'glucose', 'route': '/glucose'},
      {'title': 'Тежина', 'icon': 'weight', 'route': '/weight'},
      {'title': 'Овулација', 'icon': 'ovulation', 'route': '/ovulation'},
      {'title': 'Калкулатор', 'icon': 'calculator_pregnancy', 'route': '/calculator'},
      {'title': 'Прашај АИ', 'icon': 'ai_assistant', 'route': '/ai'},
      {'title': 'Форум', 'icon': 'forum', 'route': '/forum'},
      {'title': 'Крвен притисок', 'icon': 'blood_pressure', 'route': '/bp'},
      {'title': 'Камера', 'icon': 'camera', 'route': '/photos'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text('Сите алатки', style: TextStyle(fontWeight: FontWeight.w900)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF4E342E),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.95,
                ),
                itemCount: tools.length,
                itemBuilder: (context, index) {
                  final tool = tools[index];
                  return ToolCard(
                    title: tool['title'],
                    iconPath: 'assets/icon/3d/${tool['icon']}.png',
                    onTap: () => Navigator.pushNamed(context, tool['route']),
                  );
                },
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }
}

class ToolCard extends StatelessWidget {
  final String title;
  final String iconPath;
  final VoidCallback onTap;

  const ToolCard({
    super.key,
    required this.title,
    required this.iconPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            AdService().showInterstitialAd();
            onTap();
          },
          borderRadius: BorderRadius.circular(28),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: Image.asset(
                      iconPath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => 
                        const Icon(Icons.category_rounded, size: 45, color: Color(0xFFE8A0BF)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF4A4A4A),
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
