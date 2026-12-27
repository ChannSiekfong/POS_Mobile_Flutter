import 'package:flutter/material.dart';
import 'package:pos_mobile/service/inventory_service.dart';
import 'package:pos_mobile/model/product.dart';

class AddProductScreen extends StatefulWidget {
  final InventoryService inventory;
  final VoidCallback onSaved;
  final VoidCallback onBack;

  const AddProductScreen({
    super.key,
    required this.inventory,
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

    double price = double.parse(priceController.text.trim());

    Product product = Product(
      id: 'P${widget.inventory.products.length + 1}',
      name: nameController.text.trim(),
      category: category!,
      price: price,
      stockQuantity: int.parse(stockController.text.trim()),
      isAvailable: available,
    );

    widget.inventory.addProduct(product);
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Text('Add product', style: TextStyle(fontSize: 20)),

          TextFormField(
            controller: nameController,
            decoration: InputDecoration(labelText: 'Product name'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter product name';
              }
              return null;
            },
          ),
          TextFormField(
            controller: priceController,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Price (\$)'),
            validator: (value) {
              double? price = double.tryParse(value ?? '');

              if (price == null || !price.isFinite || price <= 0) {
                return 'Enter a valid price';
              }
              return null;
            },
          ),
          TextFormField(
            controller: stockController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Stock quantity'),
            validator: (value) {
              int? stock = int.tryParse(value ?? '');

              if (stock == null || stock < 0) {
                return 'Enter valid stock';
              }
              return null;
            },
          ),
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Category'),
            items: const [
              DropdownMenuItem(value: 'Beverages', child: Text('Beverages')),
              DropdownMenuItem(value: 'Snacks', child: Text('Snacks')),
              DropdownMenuItem(value: 'Food', child: Text('Food')),
              DropdownMenuItem(value: 'Other', child: Text('Other')),
            ],
            onChanged: (value) {
              setState(() {
                category = value;
              });
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Available for sale'),
              Switch(
                value: available,
                onChanged: (value) {
                  setState(() {
                    available = value;
                  });
                },
              ),
            ],
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF2563EB),
              foregroundColor: Colors.white,
            ),
            onPressed: saveProduct, child: Text('Save product')
          ),

          SizedBox(height: 10),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF2563EB),
              foregroundColor: Colors.white,
            ),
            onPressed: widget.onBack, child: Text('Back')
          ),
        ],
      ),
    );
  }
}
