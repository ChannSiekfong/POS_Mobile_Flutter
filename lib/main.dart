import 'package:flutter/material.dart';

import 'app.dart';
import 'data/sample_products.dart';
import 'service/inventory_service.dart';
import 'service/sales_service.dart';

void main() {
  final InventoryService inventory = InventoryService();
  loadSampleProducts(inventory);

  final SalesService sales = SalesService(inventory: inventory);

  runApp(RetailApp(inventory: inventory, sales: sales));
}
