import 'package:flutter/material.dart';

import '../helpers.dart';
import '../pos_state.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  /// Confirmation dialog so an accidental tap cannot wipe the shift log.
  Future<void> _confirmClear(BuildContext context) async {
    final pos = PosScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear shift log?'),
        content: const Text(
            'This will delete all completed orders for this shift. '
            'This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear Log'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      pos.clearShift();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Shift log cleared. New shift started.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pos = PosScope.of(context);
    final orders = pos.completed;

    return Scaffold(
      appBar: AppBar(title: const Text('Shift & Order Summary')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          //  Metric cards 
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.receipt_long,
                  label: 'Completed Orders',
                  value: '${orders.length}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  icon: Icons.payments,
                  label: 'Total Sales',
                  value: peso(pos.totalSales),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          //  Completed orders list 
          const Text('Completed Orders',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (orders.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.inbox, size: 48, color: Colors.black38),
                      SizedBox(height: 8),
                      Text('No completed orders yet.'),
                    ],
                  ),
                ),
              ),
            )
          else
            for (final o in orders)
              Card(
                child: ListTile(
                  leading:
                      CircleAvatar(child: Text(o.numberLabel.substring(1))),
                  title: Text('${o.numberLabel} • ${o.itemCount} item(s)',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${o.summary}\nPaid ${peso(o.total)} • Change ${peso(o.change)}'),
                  isThreeLine: true,
                  trailing: Text(formatTime(o.time)),
                ),
              ),
          const SizedBox(height: 16),

          //  TANGLAW / shift guide card 
          Card(
            color: const Color(0xFFFFE0B2),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb, color: Colors.orange.shade900),
                      const SizedBox(width: 8),
                      const Text('TANGLAW Shift Guide',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tanglaw means "light" - a guide that keeps us on the right '
                    'path. In a busy student cafe counter, structured order '
                    'entry keeps every item and option organized, automatic '
                    'math removes counting mistakes, and input checks catch '
                    'empty orders or short payments before they become errors. '
                    'Together they keep service clear, reliable, and '
                    'mistake-free, even during rush hours.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Clear / New shift 
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () => _confirmClear(context),
            icon: const Icon(Icons.delete_sweep),
            label: const Text('Clear / Start New Shift'),
          ),
        ],
      ),
    );
  }
}

/// A small metric card: icon + big number + label (only used by SummaryScreen).
class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: cs.onPrimaryContainer),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: cs.onPrimaryContainer)),
            Text(label, style: TextStyle(color: cs.onPrimaryContainer)),
          ],
        ),
      ),
    );
  }
}