import 'package:flutter/material.dart';

class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  // TODO: Add InventoryService and SalesService parameters
  // TODO: Add search controller and selected category variable
  // TODO: Filter products by search text and category
  // TODO: Handle quick "+" add to cart with setState()

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // TODO: Build header, search bar, category chips
        // TODO: Build 2-column product grid
        // TODO: Build bottom cart summary + "View cart" button
        child: Text('New Sale'),
      ),
    );
  }
}
