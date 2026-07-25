import 'package:flutter/material.dart';

class PremiumToolsGrid extends StatelessWidget {
  const PremiumToolsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final List<ToolItem> tools = [
      ToolItem(
        title: 'Ovulimi',
        iconPath: 'assets/icon/3d/ovulation.png',
      ),
      ToolItem(
        title: 'Pesha',
        iconPath: 'assets/icon/3d/weight.png',
      ),
      ToolItem(
        title: 'Glukoza',
        iconPath: 'assets/icon/3d/glucose.png',
      ),
      ToolItem(
        title: 'Tensioni',
        iconPath: 'assets/icon/3d/blood_pressure.png',
      ),
      ToolItem(
        title: 'Kujtesat',
        iconPath: 'assets/icon/3d/reminder.png',
      ),
      ToolItem(
        title: 'Kalkulatori',
        iconPath: 'assets/icon/3d/calculator_pregnancy.png',
      ),
      ToolItem(
        title: 'Shkelmimet',
        iconPath: 'assets/icon/3d/kick_counter.png',
      ),
      ToolItem(
        title: 'Kamera',
        iconPath: 'assets/icon/3d/camera.png',
      ),
    ];

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tools.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.0,
      ),
      itemBuilder: (context, index) {
        final tool = tools[index];
        return PremiumToolCard(
          title: tool.title,
          iconPath: tool.iconPath,
          onTap: () {
            _handleNavigation(context, tool.title);
          },
        );
      },
    );
  }

  void _handleNavigation(BuildContext context, String title) {
    switch (title) {
      case 'Ovulimi': Navigator.pushNamed(context, '/ovulation'); break;
      case 'Pesha': Navigator.pushNamed(context, '/weight'); break;
      case 'Glukoza': Navigator.pushNamed(context, '/glucose'); break;
      case 'Tensioni': Navigator.pushNamed(context, '/bp'); break;
      case 'Kujtesat': Navigator.pushNamed(context, '/reminders'); break;
      case 'Kalkulatori': Navigator.pushNamed(context, '/calculator'); break;
      case 'Shkelmimet': Navigator.pushNamed(context, '/kick-counter'); break;
      case 'Kamera': Navigator.pushNamed(context, '/photos'); break;
    }
  }
}

class PremiumToolCard extends StatelessWidget {
  final String title;
  final String iconPath;
  final VoidCallback onTap;

  const PremiumToolCard({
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
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: const Color(0xFFE8A0BF).withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      transform: Matrix4.translationValues(0, -3, 0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Image.asset(
                      iconPath,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.apps_rounded,
                          size: 40,
                          color: Color(0xFFE8A0BF),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16, left: 8, right: 8, top: 8),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4A3A3A),
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ToolItem {
  final String title;
  final String iconPath;

  ToolItem({
    required this.title,
    required this.iconPath,
  });
}
