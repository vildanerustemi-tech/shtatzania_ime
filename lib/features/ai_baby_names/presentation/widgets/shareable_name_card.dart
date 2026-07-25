import 'package:flutter/material.dart';
import '../../../../theme/baby_theme.dart';
import '../../domain/entities/baby_name.dart';

class ShareableNameCard extends StatelessWidget {
  final BabyName name;

  const ShareableNameCard({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1080,
      height: 1920,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFE4E8),
            Colors.white,
            Color(0xFFF3E5F5),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Background Decorations
          Positioned(
            top: -200,
            right: -200,
            child: CircleAvatar(
              radius: 400,
              backgroundColor: BabyTheme.primary.withOpacity(0.05),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: Icon(
              Icons.child_care_rounded,
              size: 500,
              color: BabyTheme.primary.withOpacity(0.03),
            ),
          ),
          
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 80),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 80,
                    color: BabyTheme.primary,
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Zbulova emrin perfekt!',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w600,
                      color: BabyTheme.textSecondary,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 60),
                  Text(
                    name.name,
                    style: const TextStyle(
                      fontSize: 140,
                      fontWeight: FontWeight.w900,
                      color: BabyTheme.textPrimary,
                      letterSpacing: -4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    decoration: BoxDecoration(
                      color: BabyTheme.primary,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Text(
                      name.origin.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 30,
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                  _buildSection('KUPTIMI', name.meaning),
                  const SizedBox(height: 60),
                  _buildSection('PSE TA ZGJIDHNI?', name.whyChoose),
                  const SizedBox(height: 120),
                  // App Branding
                  Column(
                    children: [
                      const Text(
                        'SHTATZANIA IME',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: BabyTheme.primary,
                          letterSpacing: 8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Asistenti juaj AI i shtatzënisë',
                        style: TextStyle(
                          fontSize: 20,
                          color: BabyTheme.textSecondary.withOpacity(0.8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: BabyTheme.primary,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 15),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
