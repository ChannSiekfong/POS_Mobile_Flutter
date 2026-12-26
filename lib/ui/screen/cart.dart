import 'package:flutter/material.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // TODO: Pass InventoryService and SalesService
  // TODO: Add method to update item quantity with setState()
  // TODO: Add method to remove an item and clear cart

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // TODO: Build header, back button, and "Clear cart" button
        // TODO: Build ListView.builder of cart items
        // TODO: Build bottom bar with total + "Proceed to payment" button
        child: Text('Cart'),
      ),
    );
  }
}
