import 'package:flutter/material.dart';

import '../helpers.dart';
import '../models.dart';
import '../pos_state.dart';
import 'summary_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController _cashCtrl = TextEditingController();
  String? _cartError; // shown when the cart is empty on checkout
  String? _cashError; // shown when the cash input is invalid

  @override
  void dispose() {
    _cashCtrl.dispose();
    super.dispose();
  }

  /// Returns the cash value if valid for the given total, otherwise null.
  /// Valid = a number AND at least equal to the total.
  double? _validCash(double total) {
    final cash = double.tryParse(_cashCtrl.text.trim());
    if (cash == null || cash < total) return null;
    return cash;
  }

  /// Runs when "Complete Order" is pressed. Validates first, then saves.
  void _completeOrder() {
    final pos = PosScope.of(context);

    // VALIDATION 1: empty cart.
    if (pos.lines.isEmpty) {
      setState(() {
        _cartError = 'Add at least one item before checking out.';
        _cashError = null;
      });
      return;
    }

    // VALIDATION 2: blank / non-numeric / insufficient cash.
    final cash = _validCash(pos.total);
    if (cash == null) {
      setState(() {
        _cartError = null;
        _cashError = 'Enter a valid cash amount at least equal to the total.';
      });
      return;
    }

    // SUCCESS: save order, clear cart (done inside completeOrder), reset field.
    final order = pos.completeOrder(cash);
    setState(() {
      _cartError = null;
      _cashError = null;
      _cashCtrl.clear();
    });
    _showReceipt(order);
  }

  /// Receipt / confirmation dialog with the change due.
  void _showReceipt(CompletedOrder order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.check_circle, color: Colors.green.shade700, size: 48),
        title: Text('Order ${order.numberLabel} Complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(order.summary),
            const Divider(),
            Text('Total:  ${peso(order.total)}'),
            Text('Cash:   ${peso(order.cash)}'),
            const SizedBox(height: 4),
            Text('CHANGE DUE: ${peso(order.change)}',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // close dialog
              Navigator.pop(context); // back to Menu for the next customer
            },
            child: const Text('New Order'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx); // close dialog
              // Replace checkout with summary so "back" returns to the Menu.
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SummaryScreen()),
              );
            },
            child: const Text('Shift Summary'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = PosScope.of(context);
    final lines = pos.lines;
    final validCash = _validCash(pos.total);

    return Scaffold(
      appBar: AppBar(title: const Text('Active Order & Checkout')),
      body: Column(
        children: [
          // Current order list (or empty state)
          Expanded(
            child: lines.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.remove_shopping_cart,
                            size: 64, color: Colors.black38),
                        const SizedBox(height: 8),
                        const Text('Your order is empty',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.restaurant_menu),
                          label: const Text('Back to Menu'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: lines.length,
                    itemBuilder: (context, i) => _OrderLineCard(line: lines[i]),
                  ),
          ),

          // Totals + payment panel (scrolls if keyboard is open)
          ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.55),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withAlpha(30), blurRadius: 8)
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Discount selector
                    Row(
                      children: [
                        const Text('Discount:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SegmentedButton<double>(
                            segments: const [
                              ButtonSegment(value: 0.0, label: Text('None')),
                              ButtonSegment(
                                  value: 0.10, label: Text('10% Promo')),
                            ],
                            selected: {pos.discountRate},
                            onSelectionChanged: (s) => pos.setDiscount(s.first),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _totalRow('Subtotal', peso(pos.subtotal)),
                    _totalRow('Discount', '- ${peso(pos.discountAmount)}'),
                    const Divider(),
                    _totalRow('TOTAL', peso(pos.total), big: true),
                    const SizedBox(height: 12),

                    // Cash input
                    TextField(
                      controller: _cashCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Cash Tendered',
                        prefixText: '₱ ',
                        border: const OutlineInputBorder(),
                        errorText: _cashError,
                      ),
                      // Rebuild on every keystroke to update the change preview
                      // and clear old errors.
                      onChanged: (_) => setState(() {
                        _cashError = null;
                        _cartError = null;
                      }),
                    ),
                    const SizedBox(height: 8),

                    // Live change preview (only when cash is valid)
                    if (lines.isNotEmpty && validCash != null)
                      Text(
                        'Change: ${peso(validCash - pos.total)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),

                    // Empty cart error banner
                    if (_cartError != null)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          border: Border.all(color: Colors.red.shade700),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error, color: Colors.red.shade700),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_cartError!,
                                  style: TextStyle(
                                      color: Colors.red.shade900,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),

                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16)),
                      onPressed: _completeOrder,
                      icon: const Icon(Icons.payments),
                      label: const Text('Complete Order',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// One row of the totals box (label on the left, value on the right).
  Widget _totalRow(String label, String value, {bool big = false}) {
    final style = TextStyle(
      fontSize: big ? 20 : 15,
      fontWeight: big ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}

/// One row in the active order: details, qty +/- buttons, remove button.
/// (only used by CheckoutScreen)
class _OrderLineCard extends StatelessWidget {
  final OrderLine line;
  const _OrderLineCard({required this.line});

  @override
  Widget build(BuildContext context) {
    final pos = PosScope.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.item.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  if (line.details.isNotEmpty)
                    Text(line.details,
                        style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 4),
                  Text(
                      '${peso(line.unitPrice)} each  →  ${peso(line.lineTotal)}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            // Quantity controls: reaching 0 removes the line automatically.
            IconButton(
              onPressed: () => pos.changeQuantity(line, -1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('${line.quantity}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(
              onPressed: () => pos.changeQuantity(line, 1),
              icon: const Icon(Icons.add_circle_outline),
            ),
            IconButton(
              tooltip: 'Remove',
              onPressed: () => pos.removeLine(line),
              icon: Icon(Icons.delete, color: Colors.red.shade700),
            ),
          ],
        ),
      ),
    );
  }
}