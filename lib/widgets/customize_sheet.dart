import 'package:flutter/material.dart';

import '../helpers.dart';
import '../models.dart';
import '../pos_state.dart';

class CustomizeSheet extends StatefulWidget {
  final MenuItem item;
  const CustomizeSheet({super.key, required this.item});

  @override
  State<CustomizeSheet> createState() => _CustomizeSheetState();
}

class _CustomizeSheetState extends State<CustomizeSheet> {
  String _size = 'Small';
  bool _iced = false;
  final Set<String> _addOns = {};
  int _quantity = 1;
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  /// Builds an OrderLine from the current choices. Used both for the live
  /// price preview and for the final "Add to Order".
  OrderLine _buildLine() => OrderLine(
        item: widget.item,
        size: _size,
        iced: _iced,
        addOns: Set.of(_addOns),
        note: _noteCtrl.text.trim(),
        quantity: _quantity,
      );

  /// Extra Shot only makes sense for coffee; Oat Milk for any drink.
  List<String> get _availableAddOns => widget.item.category == 'Coffee'
      ? ['Extra Shot', 'Oat Milk']
      : ['Oat Milk'];

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final line = _buildLine();

    return Padding(
      // Lift the sheet above the keyboard.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(item.name,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Text('${item.category} • Base ${peso(item.basePrice)}'),
            const SizedBox(height: 12),

            //  Drink-only options
            if (item.isDrink) ...[
              const Text('Size', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                segments: [
                  for (final e in sizePrices.entries)
                    ButtonSegment(
                      value: e.key,
                      label: Text('${e.key}\n+₱${e.value.toInt()}',
                          textAlign: TextAlign.center),
                    ),
                ],
                selected: {_size},
                onSelectionChanged: (s) => setState(() => _size = s.first),
              ),
              const SizedBox(height: 12),
              const Text('Serving',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Hot')),
                  ButtonSegment(value: true, label: Text('Iced')),
                ],
                selected: {_iced},
                onSelectionChanged: (s) => setState(() => _iced = s.first),
              ),
              const SizedBox(height: 12),
              const Text('Add-ons',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8,
                children: [
                  for (final a in _availableAddOns)
                    FilterChip(
                      label: Text('$a +₱${addOnPrices[a]!.toInt()}'),
                      selected: _addOns.contains(a),
                      onSelected: (on) => setState(() {
                        on ? _addOns.add(a) : _addOns.remove(a);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            // Optional note
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. Less ice, No sugar',
                border: OutlineInputBorder(),
              ),
              maxLength: 40,
            ),

            // Quantity controls (minimum 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  onPressed: _quantity > 1
                      ? () => setState(() => _quantity--)
                      : null, // disabled at 1
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('$_quantity',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                IconButton.filledTonal(
                  onPressed: () => setState(() => _quantity++),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Add to order
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                icon: const Icon(Icons.add_shopping_cart),
                label: Text('Add to Order • ${peso(line.lineTotal)}'),
                onPressed: () {
                  // Update the shared order state, then close the sheet.
                  PosScope.of(context).addLine(_buildLine());
                  Navigator.pop(context, true);
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}