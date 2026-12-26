import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import '../shared/formatters.dart';
import '../shared/widgets/common_widgets.dart';
import '../shared/widgets/product_badge.dart';
import 'add_product.dart';
import 'app_shell.dart';
import 'new_sale.dart';
import 'owner_sales.dart';

class OwnerInventoryScreen extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;
  final bool embedded;

  const OwnerInventoryScreen({
    super.key,
    required this.inventory,
    required this.sales,
    this.embedded = false,
  });

  @override
  State<OwnerInventoryScreen> createState() => _OwnerInventoryScreenState();
}

class _OwnerInventoryScreenState extends State<OwnerInventoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filteredProducts() {
    final query = _searchController.text.trim().toLowerCase();
    return widget.inventory.products.where((product) {
      if (query.isEmpty) {
        return true;
      }
      return product.name.toLowerCase().contains(query) ||
          product.id.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _openAddProduct({Product? product}) async {
    await Navigator.push(
      context,
      tabRoute(
        AddProductScreen(
          inventory: widget.inventory,
          sales: widget.sales,
          existingProduct: product,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  void _onNavTap(int index) {
    if (index == 1) {
      return;
    }
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        tabRoute(
          NewSaleScreen(
            inventory: widget.inventory,
            sales: widget.sales,
            isOwner: true,
          ),
        ),
      );
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        tabRoute(
          OwnerSalesScreen(inventory: widget.inventory, sales: widget.sales),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allProducts = widget.inventory.products;
    final lowStockCount = allProducts
        .where(
          (p) => p.isAvailable && p.stockQuantity > 0 && p.stockQuantity <= 10,
        )
        .length;
    final outOfStockCount = allProducts
        .where((p) => !p.isAvailable || p.stockQuantity == 0)
        .length;
    final filtered = _filteredProducts();

    final content = Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Inventory',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _summaryCard(
                      label: 'Products',
                      value: '${allProducts.length}',
                      valueColor: AppColors.textDark,
                    ),
                    const SizedBox(width: 10),
                    _summaryCard(
                      label: 'Low stock',
                      value: '$lowStockCount',
                      valueColor: AppColors.warning,
                    ),
                    const SizedBox(width: 10),
                    _summaryCard(
                      label: 'Out of stock',
                      value: '$outOfStockCount',
                      valueColor: AppColors.danger,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search products',
                      hintStyle: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text(
                            'No products found',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            return _buildInventoryRow(filtered[index]);
                          },
                        ),
                ),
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
            label: 'Add product',
            onPressed: () => _openAddProduct(),
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(roleLabel: 'Business Owner', sales: widget.sales),
            Expanded(child: content),
            AppBottomNav(isOwner: true, currentIndex: 1, onTap: _onNavTap),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryRow(Product product) {
    final inStock = product.isAvailable && product.stockQuantity > 0;

    return InkWell(
      onTap: () => _openAddProduct(product: product),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ProductBadge(name: product.name),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    inStock
                        ? '${product.stockQuantity} in stock · ${formatMoney(product.priceCents)}'
                        : 'Out of stock · ${formatMoney(product.priceCents)}',
                    style: TextStyle(
                      color: inStock ? AppColors.textMuted : AppColors.danger,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
