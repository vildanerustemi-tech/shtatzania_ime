import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/screens/ai/ai_assistant_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/forum_screen.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text(
          'Të gjitha mjetet',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(20.0),
              physics: const BouncingScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              childAspectRatio: 0.9,
              children: [
                ToolFullCard(
                  title: 'Bebi',
                  iconPath: 'assets/icon/3d/baby.png',
                  onTap: () => Navigator.pushNamed(context, '/baby'),
                ),
                ToolFullCard(
                  title: 'Muzikë',
                  iconPath: 'assets/icon/3d/music.png',
                  onTap: () => Navigator.pushNamed(context, '/music'),
                ),
                ToolFullCard(
                  title: 'Vitaminat',
                  iconPath: 'assets/icon/3d/vitamins.png',
                  onTap: () => Navigator.pushNamed(context, '/vitamins'),
                ),
                ToolFullCard(
                  title: 'Ushtrime',
                  iconPath: 'assets/icon/3d/exercise.png',
                  onTap: () => Navigator.pushNamed(context, '/exercises'),
                ),
                ToolFullCard(
                  title: 'Checklist',
                  iconPath: 'assets/icon/3d/checklist.png',
                  onTap: () => Navigator.pushNamed(context, '/checklist'),
                ),
                ToolFullCard(
                  title: 'Ushqimi',
                  iconPath: 'assets/icon/3d/food.png',
                  onTap: () => Navigator.pushNamed(context, '/nutrition'),
                ),
                ToolFullCard(
                  title: 'Simptomat',
                  iconPath: 'assets/icon/3d/symptoms.png',
                  onTap: () => Navigator.pushNamed(context, '/symptoms'),
                ),
                ToolFullCard(
                  title: 'Kontrollat',
                  iconPath: 'assets/icon/3d/checkups.png', // Reusing reminder icon for checkups
                  onTap: () => Navigator.pushNamed(context, '/checkups'),
                ),
                ToolFullCard(
                  title: 'Emra Bebe',
                  iconPath: 'assets/icon/3d/baby_names.png',
                  onTap: () => Navigator.pushNamed(context, '/baby-names'),
                ),
                ToolFullCard(
                  title: 'Kujtesat',
                  iconPath: 'assets/icon/3d/reminder.png',
                  onTap: () => Navigator.pushNamed(context, '/reminders'),
                ),
                ToolFullCard(
                  title: 'Shkelmimet',
                  iconPath: 'assets/icon/3d/kick_counter.png',
                  onTap: () => Navigator.pushNamed(context, '/kick-counter'),
                ),
                ToolFullCard(
                  title: 'Glukoza',
                  iconPath: 'assets/icon/3d/glucose.png',
                  onTap: () => Navigator.pushNamed(context, '/glucose'),
                ),
                ToolFullCard(
                  title: 'Pesha',
                  iconPath: 'assets/icon/3d/weight.png',
                  onTap: () => Navigator.pushNamed(context, '/weight'),
                ),
                ToolFullCard(
                  title: 'Ovulimi',
                  iconPath: 'assets/icon/3d/ovulation.png',
                  onTap: () => Navigator.pushNamed(context, '/ovulation'),
                ),
                ToolFullCard(
                  title: 'Kalkulator',
                  iconPath: 'assets/icon/3d/calculator_pregnancy.png',
                  onTap: () => Navigator.pushNamed(context, '/calculator'),
                ),
                ToolFullCard(
                  title: 'Pyet AI',
                  iconPath: 'assets/icon/3d/ai_assistant.png',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AIAssistantScreen())),
                ),
                ToolFullCard(
                  title: 'Forumi',
                  iconPath: 'assets/icon/3d/forum.png',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForumScreen())),
                ),
                ToolFullCard(
                  title: 'Tensioni',
                  iconPath: 'assets/icon/3d/blood_pressure.png',
                  onTap: () => Navigator.pushNamed(context, '/bp'),
                ),
                ToolFullCard(
                  title: 'Fotot',
                  iconPath: 'assets/icon/3d/camera.png',
                  onTap: () => Navigator.pushNamed(context, '/photos'),
                ),
              ],
            ),
          ),
          const SafeArea(child: BannerAdWidget()),
        ],
      ),
    );
  }
}

class ToolFullCard extends StatefulWidget {
  final String title;
  final String iconPath;
  final VoidCallback onTap;

  const ToolFullCard({
    super.key,
    required this.title,
    required this.iconPath,
    required this.onTap,
  });

  @override
  State<ToolFullCard> createState() => _ToolFullCardState();
}

class _ToolFullCardState extends State<ToolFullCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                // Glass Background
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.5), width: 1),
                    ),
                  ),
                ),
                // Icon Image - Filling the area
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Hero(
                      tag: widget.title,
                      child: Image.asset(
                        widget.iconPath,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.category_rounded,
                          size: 40,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
                // Tool Name Overlay at Bottom
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(0.0),
                          Colors.white.withOpacity(0.7),
                          Colors.white,
                        ],
                      ),
                    ),
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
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
