import 'package:flutter/material.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  // TODO: Pass Product, InventoryService, and SalesService
  // TODO: Add quantity variable (start at 1)
  // TODO: Handle Add to Cart and show stock error if needed

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // TODO: Build header and back button row
        // TODO: Build product image/badge box
        // TODO: Build product info card (name, category, price, stock, code)
        // TODO: Build bottom bar with QuantitySelector + "Add to cart" button
        child: Text('Product Details'),
      ),
    );
  }
}
