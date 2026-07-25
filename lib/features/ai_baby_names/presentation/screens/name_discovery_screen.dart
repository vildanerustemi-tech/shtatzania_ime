import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/baby_names_controller.dart';
import '../../domain/entities/baby_name.dart';
import 'name_comparison_screen.dart';

class NameDiscoveryScreen extends StatefulWidget {
  const NameDiscoveryScreen({super.key});

  @override
  State<NameDiscoveryScreen> createState() => _NameDiscoveryScreenState();
}

class _NameDiscoveryScreenState extends State<NameDiscoveryScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentIndex = 0;

  void _shareName(BabyName name) {
    final text = 'Zbulova emrin perfekt për bebin tonë: ${name.name}! 🎉\n\n'
        'Kuptimi: ${name.meaning}\n'
        'Origjina: ${name.origin}\n\n'
        'Gjetur me ndihmën e AI në aplikacionin "Shtatzania Ime".';
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zbuloni Emrat'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NameComparisonScreen()),
              );
            },
            icon: const Icon(Icons.compare_arrows_rounded),
            tooltip: 'Krahaso emrat',
          ),
        ],
      ),
      body: Consumer<BabyNamesController>(
        builder: (context, controller, child) {
          final names = controller.generatedNames;
          final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

          if (names.isEmpty) {
            return const Center(child: Text('Nuk u gjetën emra. Provoni përsëri.'));
          }

          return Column(
            children: [
              const SizedBox(height: 40),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: names.length,
                  onPageChanged: (index) => setState(() => _currentIndex = index),
                  itemBuilder: (context, index) {
                    final name = names[index];
                    return _NameCard(
                      name: name,
                      isFavorite: controller.isFavorite(name.name),
                      onFavoriteToggle: () => controller.toggleFavorite(name, userId),
                      onShare: () => _shareName(name),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              _buildPageIndicator(names.length),
              const SizedBox(height: 24),
              _buildInstructions(),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPageIndicator(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: _currentIndex == index ? 24 : 8,
          decoration: BoxDecoration(
            color: _currentIndex == index ? BabyTheme.primary : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildInstructions() {
    return Column(
      children: [
        Icon(Icons.swipe_rounded, color: BabyTheme.primary.withOpacity(0.5), size: 32),
        const SizedBox(height: 8),
        Text(
          'Rrëshqitni anash për të parë më shumë',
          style: TextStyle(color: BabyTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _NameCard extends StatelessWidget {
  final BabyName name;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onShare;

  const _NameCard({
    required this.name,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      child: GlassCard(
        borderRadius: 40,
        padding: EdgeInsets.zero,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildGenderBadge(),
                    IconButton(
                      onPressed: onShare,
                      icon: const Icon(Icons.ios_share_rounded, color: BabyTheme.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                Text(
                  name.name,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: BabyTheme.textPrimary,
                    letterSpacing: -1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  name.origin,
                  style: const TextStyle(
                    fontSize: 16,
                    color: BabyTheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 40),
                const Divider(),
                const SizedBox(height: 16),
                _buildInfoRow(Icons.auto_awesome_rounded, 'Kuptimi', name.meaning),
                const SizedBox(height: 16),
                _buildInfoRow(Icons.stars_rounded, 'Pse ta zgjidhni?', name.whyChoose),
                const SizedBox(height: 32),
                _buildFavoriteButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGenderBadge() {
    Color color = name.gender == 'djalë' ? Colors.blue : (name.gender == 'vajzë' ? Colors.pink : Colors.purple);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        name.gender.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: BabyTheme.textSecondary),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: BabyTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
        ),
      ],
    );
  }

  Widget _buildFavoriteButton() {
    return GestureDetector(
      onTap: onFavoriteToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isFavorite ? BabyTheme.primary : Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: BabyTheme.primary.withOpacity(isFavorite ? 0.4 : 0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: BabyTheme.primary.withOpacity(0.2)),
        ),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFavorite ? Colors.white : BabyTheme.primary,
          size: 32,
        ),
      ),
    );
  }
}
