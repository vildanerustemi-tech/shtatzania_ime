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
  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

  BabyName? _nameA;
  BabyName? _nameB;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Krahasimi i emrave',
            style: TextStyle(
              color: kTextDark,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: -1.0,
            ),
          ),
          centerTitle: false,
        ),
        body: Consumer<BabyNamesController>(
          builder: (context, controller, child) {
            final favorites = controller.favorites;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildSelector(
                          context, 
                          'Emri A', 
                          _nameA, 
                          favorites, 
                          (val) => setState(() => _nameA = val),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: kPrimary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.compare_arrows_rounded, color: kPrimary, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildSelector(
                          context, 
                          'Emri B', 
                          _nameB, 
                          favorites, 
                          (val) => setState(() => _nameB = val),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: (_nameA != null && _nameB != null)
                      ? _buildComparisonView()
                      : _buildEmptyState(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSelector(BuildContext context, String label, BabyName? current, List<BabyName> options, Function(BabyName?) onSelect) {
    return GestureDetector(
      onTap: () {
        if (options.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Së pari shtoni emra në të preferuarat.')),
          );
          return;
        }
        _showNameSelector(context, options, onSelect);
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: current != null ? kPrimary : Colors.black.withOpacity(0.05),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: (current != null ? kPrimary : Colors.black).withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(fontSize: 10, color: kTextGrey, fontWeight: FontWeight.w900, letterSpacing: 1.2),
            ),
            const SizedBox(height: 8),
            Text(
              current?.name ?? 'Zgjidh',
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.w900, 
                color: current != null ? kPrimary : kTextGrey.withOpacity(0.5),
                letterSpacing: -0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showNameSelector(BuildContext context, List<BabyName> options, Function(BabyName?) onSelect) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(28, 16, 28, 40),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Zgjidhni emrin',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final name = options[index];
                  final Color genderColor = name.gender == 'djalë' 
                      ? const Color(0xFF42A5F5) 
                      : (name.gender == 'vajzë' ? const Color(0xFFFF5F9E) : const Color(0xFF7E57C2));

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: kBackground,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      title: Text(
                        name.name, 
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: kTextDark),
                      ),
                      subtitle: Text(
                        name.origin,
                        style: TextStyle(color: genderColor, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                      trailing: Icon(Icons.add_circle_outline_rounded, color: kPrimary.withOpacity(0.5)),
                      onTap: () {
                        onSelect(name);
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      child: Column(
        children: [
          _buildComparisonCard(),
          const SizedBox(height: 32),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildComparisonCard() {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 25, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          _buildCompareRow('KUPTIMI', _nameA!.meaning, _nameB!.meaning),
          _buildDivider(),
          _buildCompareRow('ORIGJINA', _nameA!.origin, _nameB!.origin),
          _buildDivider(),
          _buildCompareRow('GJINIA', _nameA!.gender.toUpperCase(), _nameB!.gender.toUpperCase()),
          _buildDivider(),
          _buildCompareRow('POPULLARITETI', _nameA!.popularity, _nameB!.popularity),
          _buildDivider(),
          _buildCompareRow('PSE TA ZGJIDHNI?', _nameA!.whyChoose, _nameB!.whyChoose),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, color: Colors.black.withOpacity(0.05), indent: 24, endIndent: 24);
  }

  Widget _buildCompareRow(String label, String valA, String valB) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            label, 
            style: const TextStyle(fontWeight: FontWeight.w900, color: kPrimary, fontSize: 11, letterSpacing: 1.2),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  valA, 
                  textAlign: TextAlign.center, 
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF424242), height: 1.5),
                ),
              ),
              Container(
                width: 1.5, 
                height: 40, 
                color: kBackground, 
                margin: const EdgeInsets.symmetric(horizontal: 20),
              ),
              Expanded(
                child: Text(
                  valB, 
                  textAlign: TextAlign.center, 
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF424242), height: 1.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => setState(() {
              _nameA = null;
              _nameB = null;
            }),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              side: BorderSide(color: kPrimary.withOpacity(0.3), width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: const Text(
              'PASTRO', 
              style: TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: kWhite, shape: BoxShape.circle),
              child: const Icon(Icons.compare_arrows_rounded, size: 64, color: Color(0xFFF8DCE8)),
            ),
            const SizedBox(height: 32),
            const Text(
              'Krahaso dy emra',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'Zgjidhni dy emra nga lista juaj e të preferuarave për t\'i krahasuar krah për krah.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
