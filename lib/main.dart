import 'package:flutter/material.dart';

import 'app.dart';
import 'data/sample_products.dart';
import 'service/inventory_service.dart';

void main() {
  final InventoryService inventoryService = InventoryService();
  loadSampleProducts(inventoryService);

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: InventoryPage(inventoryService: inventoryService),
    ),
  );
}
