import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import '../shared/formatters.dart';
import '../shared/widgets/common_widgets.dart';
import '../shared/widgets/product_badge.dart';
import '../shared/widgets/quantity_selector.dart';
import 'app_shell.dart';

class ProductDetailsScreen extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;
  final Product product;
  final bool isOwner;

  const ProductDetailsScreen({
    super.key,
    required this.inventory,
    required this.sales,
    required this.product,
    this.isOwner = false,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;
  String? _errorMessage;

  Product get _currentProduct {
    try {
      return widget.inventory.getProduct(widget.product.id);
    } catch (_) {
      return widget.product;
    }
  }

  void _addToCart() {
    try {
      widget.sales.addToCart(_currentProduct.id, quantity: _quantity);
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Widget _buildProductImage(Product product) {
    if (product.name.toLowerCase().contains('coca-cola')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          'assets/images/coca_cola.jpg',
          height: 240,
          width: double.infinity,
          fit: BoxFit.contain,
        ),
      );
    }

    return ProductBadge(name: product.name, size: 96, fontSize: 40, radius: 16);
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = _currentProduct;
    final inStock = product.isAvailable && product.stockQuantity > 0;
    final subtotalCents = product.priceCents * _quantity;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              roleLabel: widget.isOwner
                  ? 'Business Owner'
                  : 'Employee · Cashier',
              sales: widget.sales,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BackTitleRow(title: 'Product details'),
                    const SizedBox(height: 12),
                    Container(
                      height: 240,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      alignment: Alignment.center,
                      child: _buildProductImage(product),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: const TextStyle(
                              color: AppColors.textDark,
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            product.category,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                formatMoney(product.priceCents),
                                style: const TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: inStock
                                      ? AppColors.successSoft
                                      : AppColors.dangerSoft,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  inStock
                                      ? '${product.stockQuantity} in stock'
                                      : 'Out of stock',
                                  style: TextStyle(
                                    color: inStock
                                        ? AppColors.success
                                        : AppColors.danger,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _detailRow('Product code', product.id),
                          const SizedBox(height: 10),
                          _detailRow(
                            'Unit',
                            product.category == 'Beverages' ? 'Bottle' : 'Pack',
                          ),
                          const SizedBox(height: 10),
                          Text(
                            product.name.toLowerCase().contains('coca-cola')
                                ? 'Carbonated soft drink. Sold by the bottle.'
                                : '${product.name} in ${product.category.toLowerCase()} category.',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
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
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$_quantity ${_quantity == 1 ? 'item' : 'items'}',
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        formatMoney(subtotalCents),
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      QuantitySelector(
                        quantity: _quantity,
                        onDecrease: () {
                          if (_quantity > 1) {
                            setState(() {
                              _quantity--;
                              _errorMessage = null;
                            });
                          }
                        },
                        onIncrease: () {
                          setState(() {
                            _quantity++;
                            _errorMessage = null;
                          });
                        },
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Add to cart',
                          onPressed: inStock ? _addToCart : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
