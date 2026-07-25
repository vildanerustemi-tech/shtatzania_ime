import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../../domain/entities/baby_product.dart';
import '../controllers/shopping_controller.dart';
import 'product_analysis_result_screen.dart';

class ScanHistoryScreen extends StatefulWidget {
  final bool onlyFavorites;
  const ScanHistoryScreen({super.key, this.onlyFavorites = false});

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<ShoppingController>().loadData(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.onlyFavorites ? 'Produktet e Preferuara' : 'Historiku i Skanimeve'),
      ),
      body: Consumer<ShoppingController>(
        builder: (context, controller, child) {
          final history = widget.onlyFavorites 
              ? controller.scanHistory.where((s) => s.isFavorite).toList()
              : controller.scanHistory;

          if (history.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final scan = history[index];
              return _buildHistoryItem(scan);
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
          Icon(
            widget.onlyFavorites ? Icons.star_outline_rounded : Icons.history_rounded, 
            size: 80, 
            color: Colors.grey.shade300
          ),
          const SizedBox(height: 24),
          Text(
            widget.onlyFavorites ? 'Nuk keni produkte të preferuara' : 'Nuk keni asnjë skanim ende',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(BabyProductScan scan) {
    final analysis = scan.analysis;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: PremiumCard(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductAnalysisResultScreen(scan: scan),
            ),
          );
        },
        child: Row(
          children: [
            if (scan.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(scan.imageUrl!, width: 60, height: 60, fit: BoxFit.cover),
              )
            else
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.shopping_bag_outlined, color: Colors.grey),
              ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    analysis.productName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${analysis.category} • ${DateFormat('dd MMM yyyy').format(scan.createdAt)}',
                    style: TextStyle(color: BabyTheme.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
