import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/baby_names_controller.dart';
import '../../domain/entities/baby_name.dart';

class NameComparisonScreen extends StatefulWidget {
  const NameComparisonScreen({super.key});

  @override
  State<NameComparisonScreen> createState() => _NameComparisonScreenState();
}

class _NameComparisonScreenState extends State<NameComparisonScreen> {
  BabyName? _nameA;
  BabyName? _nameB;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Krahaso Emrat'),
      ),
      body: Consumer<BabyNamesController>(
        builder: (context, controller, child) {
          final favorites = controller.favorites;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Expanded(child: _buildSelector(context, 'Emri A', _nameA, favorites, (val) => setState(() => _nameA = val))),
                    const SizedBox(width: 12),
                    const Icon(Icons.compare_arrows_rounded, color: BabyTheme.primary),
                    const SizedBox(width: 12),
                    Expanded(child: _buildSelector(context, 'Emri B', _nameB, favorites, (val) => setState(() => _nameB = val))),
                  ],
                ),
              ),
              Expanded(
                child: (_nameA != null && _nameB != null)
                    ? _buildComparisonTable()
                    : _buildEmptyState(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSelector(BuildContext context, String label, BabyName? current, List<BabyName> options, Function(BabyName?) onSelect) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) => GlassCard(
            borderRadius: 32,
            padding: const EdgeInsets.all(24),
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(options[index].name, style: const TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  onSelect(options[index]);
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: BabyTheme.primary.withOpacity(0.2)),
          boxShadow: BabyTheme.premiumShadow,
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(current?.name ?? 'Zgjidh', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: BabyTheme.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonTable() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildCompareRow('Kuptimi', _nameA!.meaning, _nameB!.meaning),
            const Divider(),
            _buildCompareRow('Origjina', _nameA!.origin, _nameB!.origin),
            const Divider(),
            _buildCompareRow('Gjinia', _nameA!.gender, _nameB!.gender),
            const Divider(),
            _buildCompareRow('Popullariteti', _nameA!.popularity, _nameB!.popularity),
            const Divider(),
            _buildCompareRow('Stili', 'Modern', 'Tradicional'), // Placeholder for style comparison
          ],
        ),
      ),
    );
  }

  Widget _buildCompareRow(String label, String valA, String valB) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: BabyTheme.primary, fontSize: 13)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(valA, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
              Container(width: 1, height: 40, color: Colors.grey.shade200, margin: const EdgeInsets.symmetric(horizontal: 10)),
              Expanded(child: Text(valB, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.compare_arrows_rounded, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('Zgjidhni dy emra nga të preferuarat\npër t\'i krahasuar', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
