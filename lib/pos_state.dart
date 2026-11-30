import 'package:flutter/material.dart';

import 'models.dart';

class PosState extends ChangeNotifier {
  /// The menu. Edit this list to change your products.
  final List<MenuItem> menu = const [
    MenuItem(id: 'c1', name: 'Espresso', category: 'Coffee', basePrice: 90),
    MenuItem(id: 'c2', name: 'Americano', category: 'Coffee', basePrice: 100),
    MenuItem(id: 'c3', name: 'Cafe Latte', category: 'Coffee', basePrice: 120),
    MenuItem(
        id: 'c4', name: 'Caramel Macchiato', category: 'Coffee', basePrice: 140),
    MenuItem(
        id: 'n1', name: 'Matcha Latte', category: 'Non-Coffee', basePrice: 130),
    MenuItem(
        id: 'n2', name: 'Hot Chocolate', category: 'Non-Coffee', basePrice: 110),
    MenuItem(
        id: 'n3',
        name: 'Strawberry Milk',
        category: 'Non-Coffee',
        basePrice: 115),
    MenuItem(
        id: 'p1', name: 'Butter Croissant', category: 'Pastries', basePrice: 75),
    MenuItem(
        id: 'p2',
        name: 'Choco Chip Cookie',
        category: 'Pastries',
        basePrice: 60),
    MenuItem(
        id: 'p3', name: 'Blueberry Muffin', category: 'Pastries', basePrice: 85),
  ];

  /// IDs of items marked "Sold Out". Muffin starts sold out for the demo.
  final Set<String> _soldOut = {'p3'};

  /// The order currently being built.
  final List<OrderLine> _lines = [];

  /// All completed orders in this shift (newest first).
  final List<CompletedOrder> _completed = [];

  /// Selected discount: 0.0 = None, 0.10 = 10% Promo.
  double _discountRate = 0.0;

  int _nextOrderNumber = 1;

  // Getters (read-only views for the UI)
  List<OrderLine> get lines => List.unmodifiable(_lines);
  List<CompletedOrder> get completed => List.unmodifiable(_completed);
  double get discountRate => _discountRate;

  /// Total number of pieces in the active order (used for the app bar badge).
  int get itemCount => _lines.fold(0, (sum, l) => sum + l.quantity);

  double get subtotal => _lines.fold(0.0, (sum, l) => sum + l.lineTotal);
  double get discountAmount => subtotal * _discountRate;
  double get total => subtotal - discountAmount;

  double get totalSales => _completed.fold(0.0, (sum, o) => sum + o.total);

  bool isSoldOut(MenuItem item) => _soldOut.contains(item.id);

  // Actions

  /// Marks an item as Sold Out / Available (long-press a card on the menu).
  void toggleSoldOut(MenuItem item) {
    if (!_soldOut.remove(item.id)) _soldOut.add(item.id);
    notifyListeners();
  }

  /// Adds a customized item to the order. Merges with an identical line.
  void addLine(OrderLine line) {
    final index = _lines.indexWhere((l) => l.sameAs(line));
    if (index >= 0) {
      _lines[index].quantity += line.quantity;
    } else {
      _lines.add(line);
    }
    notifyListeners();
  }

  /// Changes a line's quantity by [delta]. Removes the line when it hits 0.
  void changeQuantity(OrderLine line, int delta) {
    line.quantity += delta;
    if (line.quantity <= 0) _lines.remove(line);
    notifyListeners();
  }

  void removeLine(OrderLine line) {
    _lines.remove(line);
    notifyListeners();
  }

  void setDiscount(double rate) {
    _discountRate = rate;
    notifyListeners();
  }

  /// Finalizes the sale: saves a CompletedOrder, clears the cart,
  /// resets the discount, and returns the saved record.
  CompletedOrder completeOrder(double cash) {
    final order = CompletedOrder(
      number: _nextOrderNumber++,
      summary: _lines.map((l) => '${l.quantity}x ${l.item.name}').join(', '),
      itemCount: itemCount,
      total: total,
      cash: cash,
      change: cash - total,
      time: DateTime.now(),
    );
    _completed.insert(0, order);
    _lines.clear();
    _discountRate = 0.0;
    notifyListeners();
    return order;
  }

  /// Starts a new shift: wipes the completed-orders log and numbering.
  void clearShift() {
    _completed.clear();
    _nextOrderNumber = 1;
    notifyListeners();
  }
}

/// Makes PosState available to the whole widget tree.
class PosScope extends InheritedNotifier<PosState> {
  const PosScope({
    super.key,
    required PosState state,
    required super.child,
  }) : super(notifier: state);

  static PosState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PosScope>()!.notifier!;
}