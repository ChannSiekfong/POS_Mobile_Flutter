import 'cart_item.dart';

class Cart {
  final List<CartItem> _items = [];

  Cart({List<CartItem> items = const []}) {
    for (CartItem item in items) {
      addItem(item);
    }
  }

  void addItem(CartItem newItem) {
    for (CartItem savedItem in _items) {
      if (newItem.product.id == savedItem.product.id) {
        throw Exception('Product already exists in the cart.');
      }
    }

    _items.add(newItem);
  }

  List<CartItem> get items {
    return List<CartItem>.from(_items);
  }

  bool get isEmpty {
    return _items.isEmpty;
  }

  int get productCount {
    return _items.length;
  }

  int get unitCount {
    int count = 0;
    for (CartItem item in _items) {
      count = count + item.quantity;
    }
    return count;
  }

  double get total {
    double total = 0;
    for (CartItem item in _items) {
      total = total + item.total;
    }
    return double.parse(total.toStringAsFixed(2));
  }
}
