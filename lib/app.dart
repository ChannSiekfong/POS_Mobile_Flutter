import 'package:flutter/material.dart';

import 'service/inventory_service.dart';
import 'ui/screens/addProductScreen.dart';
import 'ui/screens/inventoryScreen.dart';

class InventoryPage extends StatefulWidget {
  final InventoryService inventoryService;

  const InventoryPage({super.key, required this.inventoryService});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  Future<void> openAddProduct() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(title: Text('RetailPOS')),
            body: AddProductScreen(
              inventory: widget.inventoryService,
              onSaved: () {
                Navigator.pop(context);
              },
              onBack: () {
                Navigator.pop(context);
              },
            ),
          );
        },
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('RetailPOS')),
      body: InventoryScreen(
        inventoryService: widget.inventoryService,
        onAdd: openAddProduct,
      ),
    );
  }
}
