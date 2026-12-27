import 'sale_item.dart';

class Sale {
  final String id;
  final DateTime completedAt;
  final double cashReceived;
  final List<SaleItem> _items = [];

  Sale({
    required this.id,
    required this.completedAt,
    required List<SaleItem> items,
    required this.cashReceived,
  }) {
    if (id.isEmpty || items.isEmpty) {
      throw Exception('A sale needs an ID and at least one item.');
    }
    for (SaleItem item in items) {
      _items.add(item);
    }
    if (!cashReceived.isFinite || cashReceived < total) {
      throw Exception('The cash received must cover the total.');
    }
  }

  List<SaleItem> get items {
    return List<SaleItem>.from(_items);
  }

  double get total {
    double total = 0;
    for (SaleItem item in _items) {
      total = total + item.total;
    }
    return double.parse(total.toStringAsFixed(2));
  }

  int get unitCount {
    int count = 0;
    for (SaleItem item in _items) {
      count = count + item.quantity;
    }
    return count;
  }

  double get change {
    return double.parse((cashReceived - total).toStringAsFixed(2));
  }
}
