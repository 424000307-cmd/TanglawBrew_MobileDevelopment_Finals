/// Price adjustments for each size.
const Map<String, double> sizePrices = {
  'Small': 0,
  'Medium': 15,
  'Large': 25,
};

/// Price of each optional add-on.
const Map<String, double> addOnPrices = {
  'Extra Shot': 20,
  'Oat Milk': 25,
};

/// A product on the menu.
class MenuItem {
  final String id;
  final String name;
  final String category; // Coffee, Non-Coffee, Pastries
  final double basePrice;

  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.basePrice,
  });

  /// Pastries have no size / hot-iced options.
  bool get isDrink => category != 'Pastries';
}

/// One line in the active order (an item + the chosen options).
class OrderLine {
  final MenuItem item;
  final String size;
  final bool iced;
  final Set<String> addOns;
  final String note;
  int quantity;

  OrderLine({
    required this.item,
    required this.size,
    required this.iced,
    required this.addOns,
    required this.note,
    required this.quantity,
  });

  /// Price of ONE unit = base + size + add-ons.
  double get unitPrice {
    double price = item.basePrice;
    if (item.isDrink) price += sizePrices[size] ?? 0;
    for (final a in addOns) {
      price += addOnPrices[a] ?? 0;
    }
    return price;
  }

  /// Price of the whole line = unit price x quantity.
  double get lineTotal => unitPrice * quantity;

  /// Text describing the chosen options (shown under the item name).
  String get details {
    final parts = <String>[];
    if (item.isDrink) {
      parts.add(size);
      parts.add(iced ? 'Iced' : 'Hot');
    }
    if (addOns.isNotEmpty) parts.add('+ ${addOns.join(', ')}');
    if (note.isNotEmpty) parts.add('Note: $note');
    return parts.join(' • ');
  }

  /// True if another line has exactly the same item and options,
  /// so we can merge them by increasing quantity instead of duplicating.
  bool sameAs(OrderLine o) =>
      item.id == o.item.id &&
      size == o.size &&
      iced == o.iced &&
      note == o.note &&
      addOns.length == o.addOns.length &&
      addOns.containsAll(o.addOns);
}

/// A finished (paid) order saved in the shift history.
class CompletedOrder {
  final int number;
  final String summary;
  final int itemCount;
  final double total;
  final double cash;
  final double change;
  final DateTime time;

  const CompletedOrder({
    required this.number,
    required this.summary,
    required this.itemCount,
    required this.total,
    required this.cash,
    required this.change,
    required this.time,
  });

  /// Incrementing Number
  String get numberLabel => '#${number.toString().padLeft(3, '0')}';
}