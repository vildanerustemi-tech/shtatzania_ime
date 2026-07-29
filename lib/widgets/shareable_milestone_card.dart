import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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

  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kGold = Color(0xFFD4AF37);
  static const kCream = Color(0xFFFFFDF7);
  static const kTextDark = Color(0xFF2D3142);
  static const kBackground = Color(0xFFFFF7FA);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1080,
      height: 1920,
      decoration: const BoxDecoration(
        color: kBackground,
      ),
      child: Stack(
        children: [
          // Background Aesthetic Patterns
          Positioned(
            top: -200,
            right: -200,
            child: CircleAvatar(
              radius: 500,
              backgroundColor: kPrimary.withOpacity(0.03),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 600,
              color: kGold.withOpacity(0.02),
            ),
          ),
          
          // Main Content Layer
          Center(
            child: Container(
              width: 920,
              padding: const EdgeInsets.all(60),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(80),
                border: Border.all(color: kGold.withOpacity(0.2), width: 8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 100,
                    offset: const Offset(0, 40),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Luxury Badge
                  Container(
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: kPrimary.withOpacity(0.05),
                      shape: BoxShape.circle,
                      border: Border.all(color: kGold.withOpacity(0.3), width: 2),
                    ),
                    child: Icon(
                      _getCategoryIcon(category),
                      size: 100,
                      color: kPrimary,
                    ),
                  ),
                  const SizedBox(height: 60),
                  
                  const Text(
                    'MOMENT I PAHARREUESHËM',
                    style: TextStyle(
                      color: kGold,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 10,
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  Text(
                    milestoneTitle.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: kTextDark,
                      fontSize: 84,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 60),
                  
                  // Decorative Divider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 120, height: 3, color: kGold.withOpacity(0.2)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Icon(Icons.favorite_rounded, color: kPrimary, size: 40),
                      ),
                      Container(width: 120, height: 3, color: kGold.withOpacity(0.2)),
                    ],
                  ),
                  const SizedBox(height: 60),
                  
                  Text(
                    babyName,
                    style: const TextStyle(
                      color: kPrimary,
                      fontSize: 72,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    DateFormat('dd MMMM yyyy', 'sq').format(date),
                    style: TextStyle(
                      color: kTextDark.withOpacity(0.6),
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          
          // App Branding Footer
          Positioned(
            bottom: 120,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const Icon(Icons.auto_awesome_rounded, color: kGold, size: 48),
                const SizedBox(height: 24),
                const Text(
                  'SHTATZANIA IME',
                  style: TextStyle(
                    color: kTextDark,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Kujtimet që mbeten përgjithmonë',
                  style: TextStyle(
                    color: kTextDark.withOpacity(0.5),
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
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
      default: return Icons.auto_awesome_rounded;
    }
  }
}
