import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../theme/baby_theme.dart';
import '../../../../widgets/premium_widgets.dart';
import '../controllers/shopping_controller.dart';
import '../../domain/entities/baby_product.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final TextEditingController _addItemController = TextEditingController();
  String _selectedCategory = 'Të sapolindur';
  
  final List<String> _categories = [
    'Të sapolindur',
    '0-3 muaj',
    '3-6 muaj',
    'Çanta e spitalit',
    'Ushqim',
    'Kozmetikë'
  ];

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
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Shto produkt të ri', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _addItemController,
              decoration: const InputDecoration(hintText: 'Emri i produktit'),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val!),
              decoration: const InputDecoration(labelText: 'Kategoria'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anulo')),
          ElevatedButton(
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
            child: const Text('Shto'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listat e Blerjeve'),
      ),
      body: Consumer<ShoppingController>(
        builder: (context, controller, child) {
          if (controller.shoppingList.isEmpty) {
            return _buildEmptyState();
          }

          // Group items by category
          final Map<String, List<ShoppingItem>> groupedItems = {};
          for (var item in controller.shoppingList) {
            groupedItems.putIfAbsent(item.category, () => []).add(item);
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: groupedItems.keys.map((cat) {
              return _buildCategoryGroup(cat, groupedItems[cat]!, userId);
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemDialog,
        backgroundColor: BabyTheme.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildCategoryGroup(String category, List<ShoppingItem> items, String userId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Text(
            category,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: BabyTheme.primary),
          ),
        ),
        ...items.map((item) => _buildShoppingItem(item, userId)),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildShoppingItem(ShoppingItem item, String userId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: PremiumCard(
        onTap: () => context.read<ShoppingController>().togglePurchased(item, userId),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Checkbox(
              value: item.isPurchased,
              activeColor: BabyTheme.primary,
              onChanged: (_) => context.read<ShoppingController>().togglePurchased(item, userId),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration: item.isPurchased ? TextDecoration.lineThrough : null,
                  color: item.isPurchased ? Colors.grey : Colors.black87,
                ),
              ),
            ),
            IconButton(
              onPressed: () => context.read<ShoppingController>().deleteItem(item.id, userId),
              icon: const Icon(Icons.close_rounded, size: 20, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 24),
          const Text(
            'Lista juaj është bosh',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          const Text('Shtoni produkte që ju nevojiten për bebin.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
