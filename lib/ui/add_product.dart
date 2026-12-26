import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import '../shared/formatters.dart';
import '../shared/widgets/common_widgets.dart';
import 'app_shell.dart';

class AddProductScreen extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;
  final Product? existingProduct;

  const AddProductScreen({
    super.key,
    required this.inventory,
    required this.sales,
    this.existingProduct,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final List<String> _categories = ['Beverages', 'Snacks', 'Other'];
  String? _selectedCategory;
  bool _isAvailable = true;
  String? _errorMessage;

  bool get _isEditing => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProduct;
    if (existing != null) {
      _nameController.text = existing.name;
      _priceController.text = '${existing.priceCents}';
      _stockController.text = '${existing.stockQuantity}';
      _selectedCategory = _categories.contains(existing.category)
          ? existing.category
          : 'Other';
      _isAvailable = existing.isAvailable;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _saveProduct() {
    final name = _nameController.text.trim();
    final priceText = _priceController.text.trim();
    final stockText = _stockController.text.trim();
    final category = _selectedCategory;

    if (name.isEmpty) {
      setState(() => _errorMessage = 'Product name is required.');
      return;
    }
    final priceCents = int.tryParse(priceText);
    if (priceCents == null || priceCents <= 0) {
      setState(
        () => _errorMessage = 'Enter a whole price in cents greater than zero.',
      );
      return;
    }
    final stock = int.tryParse(stockText);
    if (stock == null || stock < 0) {
      setState(() => _errorMessage = 'Enter a valid whole stock quantity.');
      return;
    }
    if (category == null || category.isEmpty) {
      setState(() => _errorMessage = 'Please select a category.');
      return;
    }

    try {
      if (_isEditing) {
        widget.inventory.updateProduct(
          Product(
            id: widget.existingProduct!.id,
            name: name,
            category: category,
            priceCents: priceCents,
            stockQuantity: stock,
            isAvailable: _isAvailable,
          ),
        );
      } else {
        final prefix = category.substring(0, 3).toUpperCase();
        final number = (widget.inventory.products.length + 1)
            .toString()
            .padLeft(3, '0');
        widget.inventory.addProduct(
          Product(
            id: '$prefix-$number',
            name: name,
            category: category,
            priceCents: priceCents,
            stockQuantity: stock,
            isAvailable: _isAvailable,
          ),
        );
      }

      showAppNotice(
        context,
        _isEditing ? 'Product updated.' : 'Product saved to inventory.',
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewCents = int.tryParse(_priceController.text.trim()) ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(roleLabel: 'Business Owner', sales: widget.sales),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BackTitleRow(
                      title: _isEditing ? 'Edit product' : 'Add product',
                    ),
                    const SizedBox(height: 16),
                    _fieldLabel('Product name'),
                    const SizedBox(height: 6),
                    _textField(
                      controller: _nameController,
                      hint: 'e.g. Mineral Water',
                    ),
                    const SizedBox(height: 12),
                    _fieldLabel('Selling price (cents)'),
                    const SizedBox(height: 6),
                    _textField(
                      controller: _priceController,
                      hint: 'e.g. 1000 for \$10.00',
                      keyboardType: TextInputType.number,
                    ),
                    if (previewCents > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Displays as ${formatMoney(previewCents)}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _fieldLabel('Starting stock quantity'),
                    const SizedBox(height: 6),
                    _textField(
                      controller: _stockController,
                      hint: '0',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    _fieldLabel('Category'),
                    const SizedBox(height: 6),
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedCategory,
                          isExpanded: true,
                          hint: const Text(
                            'Select a category',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 14,
                            ),
                          ),
                          items: _categories.map((category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Text(
                                category,
                                style: const TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 14,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCategory = value;
                              _errorMessage = null;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 76,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Available for sale',
                                  style: TextStyle(
                                    color: AppColors.textDark,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Show in the product catalog',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isAvailable,
                            activeTrackColor: AppColors.primary,
                            onChanged: (value) {
                              setState(() => _isAvailable = value);
                            },
                          ),
                        ],
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      ErrorBanner(message: _errorMessage!),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: PrimaryButton(
                label: 'Save product',
                onPressed: _saveProduct,
              ),
            ),
            AppBottomNav(
              isOwner: true,
              currentIndex: 1,
              onTap: (index) {
                if (index == 1) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacement(
                    context,
                    tabRoute(
                      OwnerHomeScreen(
                        inventory: widget.inventory,
                        sales: widget.sales,
                        initialTab: index,
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textDark,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: (_) => setState(() => _errorMessage = null),
        style: const TextStyle(color: AppColors.textDark, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
