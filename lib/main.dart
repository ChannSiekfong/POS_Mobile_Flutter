import 'package:flutter/material.dart';

import 'data/sample_products.dart';
import 'service/inventory_service.dart';
import 'service/sales_service.dart';

void main() {
  final InventoryService inventory = InventoryService();
  loadSampleProducts(inventory);
  final SalesService sales = SalesService(inventory: inventory);

  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      // TODO: Replace home with NewSaleScreen(inventory: inventory, sales: sales)
      home: Scaffold(body: Center(child: Text('RetailPOS'))),
    ),
  );
}
