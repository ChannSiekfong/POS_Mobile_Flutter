import 'package:material_ui/material_ui.dart';

import '../model/cart_item.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import 'new_sale.dart';
import 'owner_inventory.dart';
import 'owner_sales.dart';

class RoleCarts {
  static List<CartItem> employeeItems = [];
  static List<CartItem> ownerItems = [];

  static void saveAndClear(SalesService sales, {required bool isOwner}) {
    final saved = List<CartItem>.from(sales.cart.items);
    if (isOwner) {
      ownerItems = saved;
    } else {
      employeeItems = saved;
    }
    for (final item in saved) {
      sales.updateCartQuantity(item.product.id, 0);
    }
  }

  static void load(SalesService sales, {required bool isOwner}) {
    for (final item in List<CartItem>.from(sales.cart.items)) {
      sales.updateCartQuantity(item.product.id, 0);
    }
    final items = isOwner ? ownerItems : employeeItems;
    for (final item in items) {
      try {
        sales.addToCart(item.product.id, quantity: item.quantity);
      } catch (_) {}
    }
  }
}

class AppColors {
  static const background = Color(0xFFF6F8FC);
  static const navy = Color(0xFF17324F);
  static const navyLight = Color(0xFF2D527A);
  static const primary = Color(0xFF2563EB);
  static const primarySoft = Color(0xFFEDF3FF);
  static const textDark = Color(0xFF1D2B3D);
  static const textMuted = Color(0xFF64748B);
  static const border = Color(0xFFDFE6EF);
  static const success = Color(0xFF16805D);
  static const successSoft = Color(0xFFEAF6F0);
  static const warning = Color(0xFFA96815);
  static const danger = Color(0xFFBE3E45);
  static const dangerSoft = Color(0xFFFCEDEE);
}

Route<T> tabRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, _, _) => page,
    transitionDuration: const Duration(milliseconds: 140),
    reverseTransitionDuration: const Duration(milliseconds: 120),
    transitionsBuilder: (_, animation, _, child) {
      final slide = Tween<Offset>(
        begin: const Offset(0.04, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
      return SlideTransition(position: slide, child: child);
    },
  );
}

OverlayEntry? _activeNotice;

void showAppNotice(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  _activeNotice?.remove();
  _activeNotice = null;

  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isError ? AppColors.danger : AppColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.check_circle_outline,
                color: isError ? AppColors.danger : AppColors.success,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  _activeNotice = entry;
  overlay.insert(entry);
  Future.delayed(const Duration(milliseconds: 1400), () {
    if (_activeNotice == entry) {
      entry.remove();
      _activeNotice = null;
    }
  });
}

class AppHeader extends StatelessWidget {
  final String roleLabel;
  final String shopLabel;
  final SalesService? sales;
  final VoidCallback? onSwitchRole;

  const AppHeader({
    super.key,
    required this.roleLabel,
    this.shopLabel = 'Shop 1',
    this.sales,
    this.onSwitchRole,
  });

  bool get _isOwner => roleLabel == 'Business Owner';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'RetailPOS',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed:
                    onSwitchRole ??
                    () {
                      if (sales != null) {
                        RoleCarts.saveAndClear(sales!, isOwner: _isOwner);
                      }
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Switch role',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                roleLabel,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  shopLabel,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AppBottomNav extends StatelessWidget {
  final bool isOwner;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.isOwner,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _NavTab(
              icon: Icons.shopping_cart_outlined,
              label: 'Products',
              active: currentIndex == 0,
              onTap: () => onTap(0),
            ),
          ),
          if (isOwner) ...[
            const SizedBox(width: 8),
            Expanded(
              child: _NavTab(
                icon: Icons.inventory_2_outlined,
                label: 'Inventory',
                active: currentIndex == 1,
                onTap: () => onTap(1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _NavTab(
                icon: Icons.history,
                label: 'Sales',
                active: currentIndex == 2,
                onTap: () => onTap(2),
              ),
            ),
          ] else ...[
            const SizedBox(width: 8),
            Expanded(
              child: _NavTab(
                icon: Icons.history,
                label: 'Receipts',
                active: currentIndex == 1,
                onTap: () => onTap(1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      splashColor: AppColors.primarySoft,
      highlightColor: AppColors.primarySoft,
      hoverColor: AppColors.primarySoft.withValues(alpha: 0.4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        height: 52,
        decoration: BoxDecoration(
          color: active
              ? AppColors.primarySoft
              : AppColors.primarySoft.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 21,
              color: active ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: active ? AppColors.primary : AppColors.textMuted,
                fontSize: 11,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OwnerHomeScreen extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;
  final int initialTab;

  const OwnerHomeScreen({
    super.key,
    required this.inventory,
    required this.sales,
    this.initialTab = 1,
  });

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  late int _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
  }

  Widget _buildTabBody() {
    if (_currentTab == 0) {
      return NewSaleScreen(
        key: const ValueKey('owner_register'),
        inventory: widget.inventory,
        sales: widget.sales,
        isOwner: true,
        embedded: true,
      );
    }
    if (_currentTab == 1) {
      return OwnerInventoryScreen(
        key: const ValueKey('owner_inventory'),
        inventory: widget.inventory,
        sales: widget.sales,
        embedded: true,
      );
    }
    return OwnerSalesScreen(
      key: const ValueKey('owner_sales'),
      inventory: widget.inventory,
      sales: widget.sales,
      embedded: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(roleLabel: 'Business Owner', sales: widget.sales),
            Expanded(child: _buildTabBody()),
            AppBottomNav(
              isOwner: true,
              currentIndex: _currentTab,
              onTap: (index) {
                if (index != _currentTab) {
                  setState(() {
                    _currentTab = index;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
