import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import '../controllers/shopping_controller.dart';
import '../../domain/entities/baby_product.dart';
import '../utils/shopping_category_helper.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final TextEditingController _addItemController = TextEditingController();
  String _selectedCategory = 'Newborn';

  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF1A1A1A);
  static const kTextGrey = Color(0xFF757575);
  static const kSuccess = Color(0xFF4CAF50);
  static const kCardRadius = 28.0;

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<ShoppingController>().loadData(userId);
    }
  }

  @override
  void dispose() {
    _addItemController.dispose();
    super.dispose();
  }

  void _showAddItemDialog() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(kCardRadius)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  l10n.shoppingNewProduct,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                ),
                const SizedBox(height: 28),
                Text(
                  l10n.shoppingProductName,
                  style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _addItemController,
                  autofocus: true,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: kTextDark),
                  decoration: InputDecoration(
                    hintText: l10n.shoppingProductNameHint,
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
                    filled: true,
                    fillColor: kBackground,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.all(20),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  l10n.shoppingCategoryLabel,
                  style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: kBackground,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCategory,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: kPrimary),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: kTextDark, fontSize: 15),
                      items: ShoppingCategoryHelper.stableCategories.map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(ShoppingCategoryHelper.localizeCategory(c, l10n))
                      )).toList(),
                      onChanged: (val) => setModalState(() => _selectedCategory = val!),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_addItemController.text.isNotEmpty) {
                        final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
                        context.read<ShoppingController>().addShoppingItem(
                          _addItemController.text,
                          _selectedCategory,
                          userId
                        );
                        _addItemController.clear();
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimary,
                      foregroundColor: kWhite,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      elevation: 8,
                      shadowColor: kPrimary.withOpacity(0.3),
                    ),
                    child: Text(l10n.shoppingAddAction, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final l10n = AppLocalizations.of(context)!;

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
          title: Text(
            l10n.shoppingMyList,
            style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -1.0),
          ),
          centerTitle: false,
        ),
        body: Consumer<ShoppingController>(
          builder: (context, controller, child) {
            if (controller.shoppingList.isEmpty) {
              return _buildEmptyState(l10n);
            }

            final Map<String, List<ShoppingItem>> groupedItems = {};
            for (var item in controller.shoppingList) {
              // Map legacy and new categories to stable IDs for unified grouping
              final stableKey = ShoppingCategoryHelper.getStableCategory(item.category);
              groupedItems.putIfAbsent(stableKey, () => []).add(item);
            }

            final totalItems = controller.shoppingList.length;
            final purchasedItems = controller.shoppingList.where((i) => i.isPurchased).length;
            final progress = totalItems > 0 ? purchasedItems / totalItems : 0.0;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _buildProgressCard(l10n, purchasedItems, totalItems, progress),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final stableCat = groupedItems.keys.elementAt(index);
                        return _buildCategoryGroup(l10n, stableCat, groupedItems[stableCat]!, userId);
                      },
                      childCount: groupedItems.keys.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddItemDialog,
          backgroundColor: kPrimary,
          elevation: 10,
          label: Text(l10n.shoppingAddProduct, style: const TextStyle(fontWeight: FontWeight.w900, color: kWhite, letterSpacing: 1)),
          icon: const Icon(Icons.add_rounded, color: kWhite, size: 28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        ),
      ),
    );
  }

  Widget _buildProgressCard(AppLocalizations l10n, int purchased, int total, double progress) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.shoppingProgressTitle,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark),
              ),
              Text(
                '$purchased/$total',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kPrimary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: kBackground,
              valueColor: const AlwaysStoppedAnimation<Color>(kPrimary),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            progress >= 1.0 ? l10n.shoppingCompleteCongrats : l10n.shoppingIncompleteStatus,
            style: const TextStyle(color: kTextGrey, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGroup(AppLocalizations l10n, String stableCategory, List<ShoppingItem> items, String userId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, top: 20, bottom: 12),
          child: Text(
            ShoppingCategoryHelper.localizeCategory(stableCategory, l10n).toUpperCase(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
          ),
        ),
        ...items.map((item) => _buildShoppingItem(item, userId)),
      ],
    );
  }

  Widget _buildShoppingItem(ShoppingItem item, String userId) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.read<ShoppingController>().togglePurchased(item, userId),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
            child: Row(
              children: [
                Checkbox(
                  value: item.isPurchased,
                  activeColor: kPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  onChanged: (_) => context.read<ShoppingController>().togglePurchased(item, userId),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      decoration: item.isPurchased ? TextDecoration.lineThrough : null,
                      color: item.isPurchased ? kTextGrey : kTextDark,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => context.read<ShoppingController>().deleteItem(item.id, userId),
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
                    child: Icon(Icons.close_rounded, size: 16, color: Colors.red.shade300),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: kWhite, shape: BoxShape.circle),
              child: const Icon(Icons.shopping_cart_outlined, size: 64, color: Color(0xFFF8DCE8)),
            ),
            const SizedBox(height: 32),
            Text(
              l10n.shoppingEmptyTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.shoppingEmptySubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextGrey, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
