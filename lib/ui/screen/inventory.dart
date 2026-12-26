import 'package:flutter/material.dart';

import '../../model/product.dart';
import '../../service/inventory_service.dart';
import '../../shared/widgets/pos_widgets.dart';

class InventoryScreen extends StatelessWidget {
  final InventoryService inventory;
  final VoidCallback onAdd;
  final void Function(Product) onEdit;

  const InventoryScreen({
    super.key,
    required this.inventory,
    required this.onAdd,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    int lowStock = 0;
    int outOfStock = 0;
    List<Product> products = inventory.products;
    for (Product product in products) {
      if (product.stockQuantity == 0) {
        outOfStock++;
      } else if (product.stockQuantity <= 10) {
        lowStock++;
      }
    }
    return Column(
      children: [
        const Text('Inventory'),
        Text('Products: ${products.length}'),
        Text('Low stock: $lowStock'),
        Text('Out of stock: $outOfStock'),
        Expanded(
          child: ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              Product product = products[index];
              return ListTile(
                title: Text(product.name),
                subtitle: Text(
                  '${product.stockQuantity} in stock - ${money(product.priceCents)}',
                ),
                trailing: TextButton(
                  onPressed: () {
                    onEdit(product);
                  },
                  child: const Text('Edit'),
                ),
              );
            },
          ),
        ),
        ElevatedButton(onPressed: onAdd, child: const Text('Add product')),
      ],
    );
  }
}
