import 'package:flutter/material.dart';

import '../../model/product.dart';
import '../../service/inventory_service.dart';
import '../../service/sales_service.dart';
import '../../shared/widgets/pos_widgets.dart';
import '../../shared/widgets/product_card.dart';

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

  void addProduct(Product product) {
    try {
      widget.sales.addToCart(product.id);
      widget.onChanged();
    } catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorText(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> categories = ['All'];
    List<Product> products = [];
    for (Product product in widget.inventory.products) {
      if (!product.isAvailable) {
        continue;
      }
      if (!categories.contains(product.category)) {
        categories.add(product.category);
      }
      if (category == 'All' || category == product.category) {
        products.add(product);
      }
    }
    return Column(
      children: [
        const Text('Products'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (String name in categories)
                TextButton(
                  onPressed: () {
                    setState(() {
                      category = name;
                    });
                  },
                  child: Text(category == name ? '[$name]' : name),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              Product product = products[index];
              return ProductCard(
                product: product,
                onAdd: product.stockQuantity > 0
                    ? () {
                        addProduct(product);
                      }
                    : null,
              );
            },
          ),
        ),
        Text(
          '${widget.sales.cart.unitCount} items - ${money(widget.sales.cart.totalCents)}',
        ),
        ElevatedButton(
          onPressed: widget.onCart,
          child: const Text('View cart'),
        ),
      ],
    );
  }
}
