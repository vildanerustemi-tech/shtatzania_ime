import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';

class MilestoneShareCard extends StatelessWidget {
  final String babyName;
  final String milestoneTitle;
  final DateTime date;
  final String category;

  const MilestoneShareCard({
    super.key,
    required this.babyName,
    required this.milestoneTitle,
    required this.date,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    // Designed for 1080x1920 (Logical scale for screenshot capture)
    return Container(
      width: 360, // 1080 / 3
      height: 640, // 1920 / 3
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            BabyTheme.primary.withOpacity(0.9),
            BabyTheme.secondary.withOpacity(0.8),
            BabyTheme.accent.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Background Aesthetic
          _buildBackgroundElements(),
          
          // Main Content
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GlassCard(
                borderRadius: 40,
                padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                opacity: 0.15,
                blur: 25,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getCategoryIcon(category),
                        size: 50,
                        color: BabyTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'MOMENT I VEÇANTË',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      milestoneTitle.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 40),
                    Container(
                      height: 4,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 40),
                    Text(
                      babyName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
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
          
          // App Branding
          _buildBranding(),
        ],
      ),
    );
  }

  Widget _buildBackgroundElements() {
    return Stack(
      children: [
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
            Icons.child_care_rounded,
            size: 200,
            color: Colors.white.withOpacity(0.05),
          ),
        ),
      ],
    );
  }

  Widget _buildBranding() {
    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      child: Column(
        children: [
          const Icon(Icons.favorite_rounded, color: Colors.white, size: 24),
          const SizedBox(height: 12),
          const Text(
            'SHTATZANIA IME',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Shoqëruesi juaj në çdo hap',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 11,
              fontWeight: FontWeight.w700,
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
      default: return Icons.star_rounded;
    }
  }
}
