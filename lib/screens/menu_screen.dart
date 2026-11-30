import 'package:flutter/material.dart';

import '../helpers.dart';
import '../models.dart';
import '../pos_state.dart';
import '../widgets/customize_sheet.dart';
import 'checkout_screen.dart';
import 'summary_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const categories = ['All', 'Coffee', 'Non-Coffee', 'Pastries'];
  String _selectedCategory = 'All'; // local UI state: the active filter chip

  /// Handles a tap on a menu card.
  /// Sold-out items show a warning instead of silently doing nothing.
  Future<void> _onItemTap(MenuItem item) async {
    final pos = PosScope.of(context);

    if (pos.isSoldOut(item)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('${item.name} is SOLD OUT and cannot be added.'),
        ));
      return;
    }

    // Open the customization bottom sheet; it returns true when "Add" is pressed.
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CustomizeSheet(item: item),
    );

    // Confirmation message after adding.
    if (added == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          backgroundColor: Colors.green.shade700,
          content: Text('${item.name} added to order.'),
          duration: const Duration(seconds: 2),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pos = PosScope.of(context);

    // Apply the category filter.
    final items = pos.menu
        .where((m) =>
            _selectedCategory == 'All' || m.category == _selectedCategory)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tanglaw Brew',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          // Active Order / Checkout button with a badge showing item count.
          IconButton(
            tooltip: 'Active Order / Checkout',
            icon: Badge(
              label: Text('${pos.itemCount}'),
              isLabelVisible: pos.itemCount > 0,
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CheckoutScreen()),
            ),
          ),
          // Shift Summary button.
          IconButton(
            tooltip: 'Shift Summary',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SummaryScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (final c in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _selectedCategory == c,
                      onSelected: (_) => setState(() => _selectedCategory = c),
                    ),
                  ),
              ],
            ),
          ),
          // Menu list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              itemCount: items.length,
              itemBuilder: (context, i) => _MenuCard(
                item: items[i],
                soldOut: pos.isSoldOut(items[i]),
                onTap: () => _onItemTap(items[i]),
                // Long-press toggles availability (handy for demo/inventory).
                onLongPress: () => pos.toggleSoldOut(items[i]),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
                'Tip: long-press an item to mark it Sold Out / Available',
                style: TextStyle(fontSize: 12, color: Colors.black54)),
          ),
        ],
      ),
    );
  }
}

/// A single menu item card (only used by MenuScreen).
class _MenuCard extends StatelessWidget {
  final MenuItem item;
  final bool soldOut;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _MenuCard({
    required this.item,
    required this.soldOut,
    required this.onTap,
    required this.onLongPress,
  });

  IconData get _icon {
    switch (item.category) {
      case 'Coffee':
        return Icons.coffee;
      case 'Non-Coffee':
        return Icons.local_drink;
      default:
        return Icons.bakery_dining;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Opacity(
      opacity: soldOut ? 0.55 : 1, // grey out sold-out items
      child: Card(
        child: ListTile(
          onTap: onTap,
          onLongPress: onLongPress,
          leading: CircleAvatar(
            backgroundColor: cs.primaryContainer,
            child: Icon(_icon, color: cs.onPrimaryContainer),
          ),
          title: Text(item.name,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(item.category),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(peso(item.basePrice),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: soldOut ? Colors.red.shade100 : Colors.green.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  soldOut ? 'Sold Out' : 'Available',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color:
                        soldOut ? Colors.red.shade900 : Colors.green.shade900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}