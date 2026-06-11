import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';

class ShareableMilestoneCard extends StatelessWidget {
  final String babyName;
  final String milestoneTitle;
  final DateTime date;
  final String category;

  const ShareableMilestoneCard({
    super.key,
    required this.babyName,
    required this.milestoneTitle,
    required this.date,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    // This widget is designed to be captured at 1080x1920 resolution.
    // We design it for a 360x640 canvas (1/3 scale) which matches typical phone aspect ratios.
    return Container(
      width: 360,
      height: 640,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            BabyTheme.primary,
            BabyTheme.secondary,
            BabyTheme.accent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Background Aesthetic Patterns
          Positioned(
            top: -100,
            right: -100,
            child: CircleAvatar(
              radius: 150,
              backgroundColor: Colors.white.withOpacity(0.1),
            ),
          ),
          Positioned(
            bottom: 50,
            left: -50,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 250,
              color: Colors.white.withOpacity(0.05),
            ),
          ),
          
          // Main Content Layer
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: GlassCard(
                borderRadius: 40,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                opacity: 0.15,
                blur: 25,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon Badge
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getCategoryIcon(category),
                        size: 48,
                        color: BabyTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    Text(
                      'MOMENT I PAHARREUESHËM',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    Text(
                      milestoneTitle.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Divider
                    Container(
                      height: 4,
                      width: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    Text(
                      babyName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat('dd MMMM yyyy', 'sq').format(date),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // App Branding Footer
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 24),
                const SizedBox(height: 12),
                const Text(
                  'SHTATZANIA IME',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Shoqëruesi juaj në çdo hap',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat) {
      case 'motor': return Icons.directions_run_rounded;
      case 'language': return Icons.forum_rounded;
      case 'social': return Icons.emoji_emotions_rounded;
      case 'cognitive': return Icons.psychology_rounded;
      case 'certificate': return Icons.workspace_premium_rounded;
      default: return Icons.star_rounded;
    }
  }
}
