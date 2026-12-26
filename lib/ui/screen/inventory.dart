import 'package:flutter/material.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  // TODO: Pass InventoryService
  // TODO: Add search TextEditingController
  // TODO: Count total products, low stock, and out of stock items

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // TODO: Build header and 3 summary cards (Products, Low stock, Out of stock)
        // TODO: Build search input
        // TODO: Build ListView.builder of products (tap row to edit)
        // TODO: Build bottom "+ Add product" button
        child: Text('Inventory'),
      ),
    );
  }
}
