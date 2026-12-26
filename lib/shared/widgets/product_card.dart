import 'package:flutter/material.dart';

import '../../model/product.dart';
import 'pos_widgets.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onAdd;

  const ProductCard({super.key, required this.product, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(product.name),
      subtitle: Text(
        '${money(product.priceCents)} - ${product.stockQuantity} in stock',
      ),
      trailing: IconButton(onPressed: onAdd, icon: const Icon(Icons.add)),
    );
  }
}
