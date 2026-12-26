import 'package:material_ui/material_ui.dart';

import '../model/cart_item.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import '../shared/formatters.dart';
import '../shared/widgets/common_widgets.dart';
import '../shared/widgets/product_badge.dart';
import '../shared/widgets/quantity_selector.dart';
import 'app_shell.dart';
import 'cash_payment.dart';

class CartScreen extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;
  final bool isOwner;

  const CartScreen({
    super.key,
    required this.inventory,
    required this.sales,
    this.isOwner = false,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  void _updateQuantity(String productId, int quantity) {
    try {
      setState(() {
        widget.sales.updateCartQuantity(productId, quantity);
      });
    } catch (e) {
      showAppNotice(
        context,
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  void _clearCart() {
    final items = widget.sales.cart.items;
    setState(() {
      for (final item in items) {
        widget.sales.updateCartQuantity(item.product.id, 0);
      }
    });
  }

  Future<void> _goToPayment() async {
    await Navigator.push(
      context,
      tabRoute(
        CashPaymentScreen(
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

  @override
  Widget build(BuildContext context) {
    final cart = widget.sales.cart;
    final items = cart.items;
    final unitWord = cart.unitCount == 1 ? 'unit' : 'units';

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
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    BackTitleRow(
                      title: 'Your cart',
                      trailing: cart.isEmpty
                          ? null
                          : TextButton(
                              onPressed: _clearCart,
                              child: const Text(
                                'Clear cart',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: cart.isEmpty
                          ? const Center(
                              child: Text(
                                'Your cart is empty',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 14,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                return _buildCartLine(items[index]);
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
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Subtotal',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              formatMoney(cart.totalCents),
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Quantity',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${cart.unitCount} $unitWord',
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              formatMoney(cart.totalCents),
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'Proceed to payment',
                    onPressed: cart.isEmpty ? null : _goToPayment,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartLine(CartItem item) {
    final product = item.product;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductBadge(name: product.name, size: 40, fontSize: 16),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatMoney(product.priceCents)} each',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    QuantitySelector(
                      quantity: item.quantity,
                      onDecrease: () {
                        if (item.quantity > 1) {
                          _updateQuantity(product.id, item.quantity - 1);
                        }
                      },
                      onIncrease: () {
                        _updateQuantity(product.id, item.quantity + 1);
                      },
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _updateQuantity(product.id, 0),
                      tooltip: 'Remove item',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.danger,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            formatMoney(item.totalCents),
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
