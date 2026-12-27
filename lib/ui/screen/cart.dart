import 'package:flutter/material.dart';

import '../../model/cart_item.dart';
import '../../service/sales_service.dart';

const Color blue = Color(0xFF2563EB);

class CartScreen extends StatefulWidget {
  final SalesService sales;
  final VoidCallback onBack;
  final VoidCallback onPayment;
  final VoidCallback onChanged;

  const CartScreen({
    super.key,
    required this.sales,
    required this.onBack,
    required this.onPayment,
    required this.onChanged,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  void updateQuantity(CartItem item, int quantity) {
    if (quantity > item.product.stockQuantity) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Not enough stock')));
      return;
    }
    widget.sales.updateCartQuantity(item.product.id, quantity);
    setState(() {});
    widget.onChanged();
  }

  void clearCart() {
    for (CartItem item in widget.sales.cart.items) {
      updateQuantity(item, 0);
    }
  }

  String dollars(int cents) {
    return '\$${(cents / 100).toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    List<CartItem> items = widget.sales.cart.items;

    return Column(
      children: [
        const SizedBox(height: 16),
        TextButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: blue,
            foregroundColor: Colors.white,
          ),
          onPressed: widget.onBack,
          child: const Text('Back to product'),
        ),
        const Text('Cart'),
        Expanded(
          child: ListView(
            children: [
              for (CartItem item in items)
                ListTile(
                  title: Text('${item.product.name} x ${item.quantity}'),
                  subtitle: Text(dollars(item.totalCents)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () =>
                            updateQuantity(item, item.quantity - 1),
                        icon: const Icon(Icons.remove),
                      ),
                      IconButton(
                        onPressed: () =>
                            updateQuantity(item, item.quantity + 1),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Text('Total: ${dollars(widget.sales.cart.totalCents)}'),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: blue),
          onPressed: items.isEmpty ? null : clearCart,
          child: const Text('Clear cart'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: blue,
            foregroundColor: Colors.white,
          ),
          onPressed: items.isEmpty ? null : widget.onPayment,
          child: const Text('Proceed to payment'),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
