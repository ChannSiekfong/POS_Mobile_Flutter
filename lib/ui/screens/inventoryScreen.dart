import 'package:flutter/material.dart';
import 'package:pos_mobile/model/product.dart';
import 'package:pos_mobile/service/inventory_service.dart';

class InventoryScreen extends StatelessWidget {
  final InventoryService inventoryService;
  final VoidCallback onAdd;

  const InventoryScreen({
    super.key,
    required this.inventoryService,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    List<Product> products = inventoryService.products;

    int lowStock = 0;
    int outOfStock = 0;

    for (Product product in products) {
      if (product.stockQuantity == 0) {
        outOfStock++;
      } else if (product.stockQuantity <= 5) {
        lowStock++;
      }
    }

    return Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Inventory', style: TextStyle(fontSize: 20)),
          SizedBox(height: 10),
          Row(
            children: [
              Text('Products: ${products.length}'),
              SizedBox(width: 10),
              Text('Low stock: $lowStock'),
              SizedBox(width: 10),
              Text('Out of stock: $outOfStock'),
            ]
          ),
      
          Expanded(
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                Product product = products[index];
                return ProductTile(product: product);
              },
            ),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF2563EB),
              foregroundColor: Colors.white,
            ),
            onPressed: onAdd, child: Text('Add product')
          ),
        ],
      ),
    );
  }
}

class ProductTile extends StatelessWidget {
  final Product product;

  const ProductTile({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(10),
      ),

      child: ListTile(
        title: Text(product.name),
        subtitle: Text(
          '${product.stockQuantity} in stock - '
          '\$${product.price.toStringAsFixed(2)}',
        ),
      ),
    );
  }
}
