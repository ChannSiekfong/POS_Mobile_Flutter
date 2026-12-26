import 'package:flutter/material.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  // TODO: Pass InventoryService and optional existing Product (for editing)
  // TODO: Add controllers for name, price (cents), and stock quantity
  // TODO: Add selected category and isAvailable bool
  // TODO: Validate inputs and call addProduct() or updateProduct()

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // TODO: Build header and back button row
        // TODO: Build text fields for name, price, and stock
        // TODO: Build category dropdown and availability switch
        // TODO: Show error message if validation fails
        // TODO: Build bottom "Save product" button
        child: Text('Add Product'),
      ),
    );
  }
}
