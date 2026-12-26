import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../model/sale.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import '../shared/formatters.dart';
import '../shared/widgets/common_widgets.dart';
import '../shared/widgets/product_badge.dart';
import 'app_shell.dart';
import 'cart.dart';
import 'owner_inventory.dart';
import 'owner_sales.dart';
import 'product_details.dart';
import 'receipt.dart';

class NewSaleScreen extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;
  final bool isOwner;
  final int initialTab;
  final bool embedded;

  const NewSaleScreen({
    super.key,
    required this.inventory,
    required this.sales,
    this.isOwner = false,
    this.initialTab = 0,
    this.embedded = false,
  });

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = [
    'All items',
    'Beverages',
    'Snacks',
    'Other',
  ];
  String _selectedCategory = 'All items';
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filteredProducts() {
    final query = _searchController.text.trim().toLowerCase();
    return widget.inventory.products.where((product) {
      final matchCategory =
          _selectedCategory == 'All items' ||
          product.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchSearch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.id.toLowerCase().contains(query);
      return matchCategory && matchSearch;
    }).toList();
  }

  void _quickAdd(Product product) {
    try {
      setState(() {
        widget.sales.addToCart(product.id, quantity: 1);
      });
      showAppNotice(context, 'Added ${product.name} to cart');
    } catch (e) {
      showAppNotice(
        context,
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  Future<void> _openProductDetails(Product product) async {
    await Navigator.push(
      context,
      tabRoute(
        ProductDetailsScreen(
          inventory: widget.inventory,
          sales: widget.sales,
          product: product,
          isOwner: widget.isOwner,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openCart() async {
    await Navigator.push(
      context,
      tabRoute(
        CartScreen(
          inventory: widget.inventory,
          sales: widget.sales,
          isOwner: widget.isOwner,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  void _onNavTap(int index) {
    if (widget.isOwner) {
      if (index == 0) {
        return;
      }
      if (index == 1) {
        Navigator.pushReplacement(
          context,
          tabRoute(
            OwnerInventoryScreen(
              inventory: widget.inventory,
              sales: widget.sales,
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
    } else {
      setState(() {
        _selectedTab = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final showReceipts = !widget.isOwner && _selectedTab == 1;
    final body = showReceipts ? _buildReceiptsBody() : _buildRegisterBody();

    if (widget.embedded) {
      return body;
    }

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
            Expanded(child: body),
            AppBottomNav(
              isOwner: widget.isOwner,
              currentIndex: widget.isOwner ? 0 : _selectedTab,
              onTap: _onNavTap,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterBody() {
    final products = _filteredProducts();
    final cart = widget.sales.cart;
    final productLabel = cart.productCount == 1 ? 'product' : 'products';
    final unitLabel = cart.unitCount == 1 ? 'unit' : 'units';

    return Column(
      key: const ValueKey('register'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'New sale',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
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
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((category) {
                    final selected = category == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: selected
                                ? null
                                : Border.all(color: AppColors.border),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            category,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? const Center(
                  child: Text(
                    'No products found',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 132,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    return _buildProductCard(products[index]);
                  },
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
                    '${cart.productCount} $productLabel · ${cart.unitCount} $unitLabel',
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    formatMoney(cart.totalCents),
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'View cart',
                onPressed: cart.isEmpty ? null : _openCart,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReceiptsBody() {
    final salesList = widget.sales.sales;

    return Padding(
      key: const ValueKey('receipts'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent receipts',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Completed sales on this device.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: salesList.isEmpty
                ? const Center(
                    child: Text(
                      'No receipts yet. Complete a sale first.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: salesList.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      return _buildReceiptRow(salesList[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(Sale sale) {
    final itemWord = sale.unitCount == 1 ? 'item' : 'items';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          tabRoute(
            ReceiptScreen(
              inventory: widget.inventory,
              sales: widget.sales,
              sale: sale,
              isOwner: widget.isOwner,
              fromHistory: true,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#${sale.id}',
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatDate(sale.completedAt)} · ${sale.unitCount} $itemWord',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Text(
              formatMoney(sale.totalCents),
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final inStock = product.isAvailable && product.stockQuantity > 0;

    return InkWell(
      onTap: () => _openProductDetails(product),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                ProductBadge(
                  name: product.name,
                  size: 28,
                  fontSize: 14,
                  radius: 6,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    inStock
                        ? '${product.stockQuantity} in stock'
                        : 'Out of stock',
                    style: TextStyle(
                      color: inStock ? AppColors.textMuted : AppColors.danger,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatMoney(product.priceCents),
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                InkWell(
                  onTap: inStock ? () => _quickAdd(product) : null,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: inStock
                          ? AppColors.primarySoft
                          : const Color(0xFFEEF0F3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '+',
                      style: TextStyle(
                        color: inStock
                            ? AppColors.primary
                            : const Color(0xFFA2AAB6),
                        fontSize: 23,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
