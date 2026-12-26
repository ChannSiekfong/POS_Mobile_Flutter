import 'package:flutter/material.dart';

import '../../model/cart_item.dart';
import '../../service/sales_service.dart';
import '../../shared/widgets/pos_widgets.dart';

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
  void updateQuantity(String id, int quantity) {
    try {
      widget.sales.updateCartQuantity(id, quantity);
      setState(() {});
      widget.onChanged();
    } catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorText(error))));
    }
  }

  void clearCart() {
    for (CartItem item in widget.sales.cart.items) {
      widget.sales.updateCartQuantity(item.product.id, 0);
    }
    setState(() {});
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    List<CartItem> items = widget.sales.cart.items;
    return Column(
      children: [
        TextButton(
          onPressed: widget.onBack,
          child: const Text('Back to product'),
        ),
        const Text('Cart'),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('Your cart is empty'))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    CartItem item = items[index];
                    return Column(
                      children: [
                        Text(item.product.name),
                        Text(
                          '${money(item.product.priceCents)} each - ${money(item.totalCents)}',
                        ),
                        QuantitySelector(
                          quantity: item.quantity,
                          onDecrease: item.quantity > 1
                              ? () {
                                  updateQuantity(
                                    item.product.id,
                                    item.quantity - 1,
                                  );
                                }
                              : null,
                          onIncrease: () {
                            updateQuantity(item.product.id, item.quantity + 1);
                          },
                        ),
                        TextButton(
                          onPressed: () {
                            updateQuantity(item.product.id, 0);
                          },
                          child: const Text('Remove'),
                        ),
                      ],
                    );
                  },
                ),
        ),
        PaymentSummary(total: widget.sales.cart.totalCents),
        TextButton(
          onPressed: items.isEmpty ? null : clearCart,
          child: const Text('Clear cart'),
        ),
        ElevatedButton(
          onPressed: items.isEmpty ? null : widget.onPayment,
          child: const Text('Proceed to payment'),
        ),
      ],
    );
  }
}
