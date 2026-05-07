import 'package:flutter/material.dart';

class PremiumToolsGrid extends StatelessWidget {
  const PremiumToolsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final List<ToolItem> tools = [
      ToolItem(
        title: 'Овулација',
        iconPath: 'assets/icons/3d/ovulation.png',
      ),
      ToolItem(
        title: 'Контракции',
        iconPath: 'assets/icons/3d/contraction_timer.png',
      ),
      ToolItem(
        title: 'Гликоза',
        iconPath: 'assets/icons/3d/glucose.png',
      ),
      ToolItem(
        title: 'Тежина',
        iconPath: 'assets/icons/3d/weight_tracker.png',
      ),
      ToolItem(
        title: 'Притисок',
        iconPath: 'assets/icons/3d/blood_pressure.png',
      ),
      ToolItem(
        title: 'Потсетници',
        iconPath: 'assets/icons/3d/reminders.png',
      ),
      ToolItem(
        title: 'Датум на породување',
        iconPath: 'assets/icons/3d/due_date.png',
      ),
      ToolItem(
        title: 'AI',
        iconPath: 'assets/icons/3d/ai_assistant.png',
      ),
      ToolItem(
        title: 'Форум',
        iconPath: 'assets/icons/3d/forum.png',
      ),
      ToolItem(
        title: 'Движења на бебето',
        iconPath: 'assets/icons/3d/baby_kicks.png',
      ),
      ToolItem(
        title: 'Раст на бебето',
        iconPath: 'assets/icons/3d/baby_growth.png',
      ),
      ToolItem(
        title: 'Профил',
        iconPath: 'assets/icons/3d/user_profile.png',
      ),
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tools.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        final tool = tools[index];
        return PremiumToolCard(
          title: tool.title,
          iconPath: tool.iconPath,
          onTap: () {
            debugPrint('${tool.title} clicked');
          },
        );
      },
    );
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFFCFD),
                Color(0xFFFDF6F8),
              ],
            ),
            border: Border.all(
              color: const Color(0xFFF3D7E3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE8A0BF).withOpacity(0.10),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.75),
                blurRadius: 8,
                offset: const Offset(-2, -2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFF7FA),
                        Color(0xFFF9EEF2),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE8A0BF).withOpacity(0.08),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    iconPath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.image_not_supported_outlined,
                        size: 30,
                        color: Color(0xFFC89AB0),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6E5560),
                    height: 1.2,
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

class ToolItem {
  final String title;
  final String iconPath;

  ToolItem({
    required this.title,
    required this.iconPath,
  });
}
