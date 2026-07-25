import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/baby_names_controller.dart';
import '../../domain/entities/baby_name.dart';

class FavoriteNamesScreen extends StatefulWidget {
  const FavoriteNamesScreen({super.key});

  @override
  State<FavoriteNamesScreen> createState() => _FavoriteNamesScreenState();
}

class _FavoriteNamesScreenState extends State<FavoriteNamesScreen> {
  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<BabyNamesController>().loadFavorites(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emrat e Preferuar'),
      ),
      body: Consumer<BabyNamesController>(
        builder: (context, controller, child) {
          if (controller.favorites.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: controller.favorites.length,
            itemBuilder: (context, index) {
              final name = controller.favorites[index];
              return _buildFavoriteItem(name);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bookmark_border_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 24),
          const Text(
            'Nuk keni asnjë emër të ruajtur',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          const Text(
            'Emrat që pëlqeni do të shfaqen këtu.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteItem(BabyName name) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    Color genderColor = name.gender == 'djalë' ? Colors.blue : (name.gender == 'vajzë' ? Colors.pink : Colors.purple);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: PremiumCard(
        onTap: () => _showNameDetails(name),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: genderColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  name.name[0],
                  style: TextStyle(color: genderColor, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Text(
                    name.origin,
                    style: TextStyle(color: BabyTheme.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => context.read<BabyNamesController>().toggleFavorite(name, userId),
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            ),
          ],
        ),
      ),
    );
  }

  void _showNameDetails(BabyName name) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => GlassCard(
        borderRadius: 32,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Text(name.name, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            _buildDetailRow('Kuptimi', name.meaning),
            _buildDetailRow('Origjina', name.origin),
            _buildDetailRow('Popullariteti', name.popularity),
            _buildDetailRow('Pse ta zgjidhni?', name.whyChoose),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: BabyTheme.primary, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }
}
