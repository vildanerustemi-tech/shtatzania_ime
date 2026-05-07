import 'dart:ui';
import 'package:flutter/material.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text('Сите алатки'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF4E342E),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Сè што ви е потребно за време на бременоста',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF8D6E63),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.9,
                children: [
                  ToolCard(
                    title: 'Симптоми',
                    iconPath: 'assets/icon/3d/symptoms.png',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SymptomsScreen())),
                  ),
                  ToolCard(
                    title: 'Исхрана',
                    iconPath: 'assets/icon/3d/food.png',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NutritionScreen())),
                  ),
                  ToolCard(
                    title: 'Вежби',
                    iconPath: 'assets/icon/3d/exercise.png',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExerciseScreen())),
                  ),
                  ToolCard(
                    title: 'Прегледи',
                    iconPath: 'assets/icon/3d/checkups.png',
                    onTap: () => Navigator.pushNamed(context, '/calendar'),
                  ),
                  ToolCard(
                    title: 'Имиња за бебиња',
                    iconPath: 'assets/icon/3d/baby_names.png',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BabyNamesScreen())),
                  ),
                  ToolCard(
                    title: 'Листа',
                    iconPath: 'assets/icon/3d/checklist.png',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChecklistScreen())),
                  ),
                  ToolCard(
                    title: 'Музика',
                    iconPath: 'assets/icon/3d/music.png',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MusicScreen())),
                  ),
                  ToolCard(
                    title: 'AI Асистент',
                    iconPath: 'assets/icon/3d/ai_assistant.png',
                    onTap: () => Navigator.pushNamed(context, '/main', arguments: 2),
                  ),
                  ToolCard(
                    title: 'Форум',
                    iconPath: 'assets/icon/3d/forum.png',
                    onTap: () => Navigator.pushNamed(context, '/main', arguments: 3),
                  ),
                  ToolCard(
                    title: 'Витамини',
                    iconPath: 'assets/icon/3d/vitamins.png',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VitaminsScreen())),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.65),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: Colors.white.withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE8A0BF).withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 70,
                      width: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.8),
                            blurRadius: 15,
                            spreadRadius: -5,
                          ),
                        ],
                      ),
                      child: Image.asset(
                        iconPath,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => 
                          const Icon(Icons.category_rounded, size: 40, color: Color(0xFFE8A0BF)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4E342E),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Placeholder Screens
class SymptomsScreen extends StatelessWidget {
  const SymptomsScreen({super.key});
  @override
  Widget build(BuildContext context) => _Placeholder(title: "Симптоми");
}

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});
  @override
  Widget build(BuildContext context) => _Placeholder(title: "Исхрана");
}

class ExerciseScreen extends StatelessWidget {
  const ExerciseScreen({super.key});
  @override
  Widget build(BuildContext context) => _Placeholder(title: "Вежби");
}

class BabyNamesScreen extends StatelessWidget {
  const BabyNamesScreen({super.key});
  @override
  Widget build(BuildContext context) => _Placeholder(title: "Имиња за бебиња");
}

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});
  @override
  Widget build(BuildContext context) => _Placeholder(title: "Листа");
}

class MusicScreen extends StatelessWidget {
  const MusicScreen({super.key});
  @override
  Widget build(BuildContext context) => _Placeholder(title: "Музика");
}

class VitaminsScreen extends StatelessWidget {
  const VitaminsScreen({super.key});
  @override
  Widget build(BuildContext context) => _Placeholder(title: "Витамини");
}

class _Placeholder extends StatelessWidget {
  final String title;
  const _Placeholder({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_awesome, size: 80, color: Color(0xFFE8A0BF)),
            const SizedBox(height: 16),
            Text(
              "Наскоро",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }
}
