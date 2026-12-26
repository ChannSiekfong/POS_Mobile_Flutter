import 'package:flutter/material.dart';

import '../../model/product.dart';
import '../../service/inventory_service.dart';
import '../../shared/widgets/pos_widgets.dart';

class AddProductScreen extends StatefulWidget {
  final InventoryService inventory;
  final Product? product;
  final VoidCallback onSaved;
  final VoidCallback onBack;

  const AddProductScreen({
    super.key,
    required this.inventory,
    this.product,
    required this.onSaved,
    required this.onBack,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  String? category;
  bool available = true;

  @override
  void initState() {
    super.initState();
    Product? product = widget.product;
    if (product != null) {
      nameController.text = product.name;
      priceController.text = (product.priceCents / 100).toStringAsFixed(2);
      stockController.text = '${product.stockQuantity}';
      category = product.category;
      available = product.isAvailable;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    super.dispose();
  }

  void saveProduct() {
    if (!formKey.currentState!.validate()) {
      return;
    }
    if (category == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select a category')));
      return;
    }
    String id = '';
    if (widget.product != null) {
      id = widget.product!.id;
    } else {
      int number = 1;
      bool found = true;
      while (found) {
        id = 'PRD-${number.toString().padLeft(3, '0')}';
        found = false;
        for (Product product in widget.inventory.products) {
          if (product.id == id) {
            found = true;
          }
        }
        number++;
      }
    }
    Product product = Product(
      id: id,
      name: nameController.text.trim(),
      priceCents: parseMoney(priceController.text)!,
      stockQuantity: int.parse(stockController.text.trim()),
      category: category!,
      isAvailable: available,
    );
    if (widget.product == null) {
      widget.inventory.addProduct(product);
    } else {
      widget.inventory.updateProduct(product);
    }
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    List<String> categories = [
      'Beverages',
      'Snacks',
      'Food',
      'Personal care',
      'Other',
    ];
    for (Product product in widget.inventory.products) {
      if (!categories.contains(product.category)) {
        categories.add(product.category);
      }
    }
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextButton(
            onPressed: widget.onBack,
            child: const Text('Back to inventory'),
          ),
          Text(widget.product == null ? 'Add product' : 'Edit product'),
          TextFormField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Product name'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter a product name';
              }
              return null;
            },
          ),
          TextFormField(
            controller: priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Selling price'),
            validator: (value) {
              int? price = parseMoney(value ?? '');
              if (price == null || price <= 0) {
                return 'Enter a positive price';
              }
              return null;
            },
          ),
          TextFormField(
            controller: stockController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Stock quantity'),
            validator: (value) {
              int? stock = int.tryParse((value ?? '').trim());
              if (stock == null || stock < 0) {
                return 'Enter a whole number of zero or more';
              }
              return null;
            },
          ),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(hintText: 'Select a category'),
            items: [
              for (String name in categories)
                DropdownMenuItem(value: name, child: Text(name)),
            ],
            onChanged: (value) {
              setState(() {
                category = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('Available for sale'),
            value: available,
            onChanged: (value) {
              setState(() {
                available = value;
              });
            },
          ),
          ElevatedButton(
            onPressed: saveProduct,
            child: const Text('Save product'),
          ),
        ],
      ),
    );
  }
}
