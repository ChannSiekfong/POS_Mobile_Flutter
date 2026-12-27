import 'package:flutter/material.dart';

import '../../model/product.dart';
import '../../service/inventory_service.dart';
import '../../service/sales_service.dart';

const Color blue = Color(0xFF2563EB);

class ProductScreen extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;
  final VoidCallback onCart;
  final VoidCallback onChanged;

  const ProductScreen({
    super.key,
    required this.inventory,
    required this.sales,
    required this.onCart,
    required this.onChanged,
  });

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  String category = 'All';

  String dollars(int cents) {
    return '\$${(cents / 100).toStringAsFixed(2)}';
  }

  void addProduct(Product product) {
    int inCart = 0;
    for (var item in widget.sales.cart.items) {
      if (item.product.id == product.id) {
        inCart = item.quantity;
      }
    }

    if (inCart >= product.stockQuantity) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Not enough stock')));
      return;
    }

    widget.sales.addToCart(product.id);
    widget.onChanged();
  }

  Widget productCard(Product product) {
    int stock = product.stockQuantity;

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(radius: 14, child: Text(product.name[0])),
                Text(stock > 0 ? '$stock in stock' : 'Out of stock'),
              ],
            ),
            Text(product.name),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(dollars(product.priceCents)),
                IconButton.filledTonal(
                  onPressed: stock > 0 ? () => addProduct(product) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<String> categories = ['All'];
    List<Product> products = [];

    for (Product product in widget.inventory.products) {
      if (!product.isAvailable) continue;
      if (!categories.contains(product.category)) {
        categories.add(product.category);
      }
      if (category == 'All' || category == product.category) {
        products.add(product);
      }
    }

    final cart = widget.sales.cart;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text('New sale', style: TextStyle(fontSize: 20)),

          Wrap(
            spacing: 8,
            children: [
              for (String name in categories)
                ChoiceChip(
                  label: Text(name == 'All' ? 'All items' : name),
                  selected: category == name,
                  onSelected: (_) => setState(() => category = name),
                ),
            ],
          ),

          Expanded(
            child: GridView(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 140,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              children: [
                for (Product product in products) productCard(product),
              ],
            ),
          ),

          Text(
            '${cart.productCount} products · ${cart.unitCount} units - ${dollars(cart.totalCents)}',
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: blue),
            onPressed: widget.onCart,
            child: const Text('View cart'),
          ),
        ],
      ),
    );
  }
}
