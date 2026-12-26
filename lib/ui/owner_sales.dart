import 'package:material_ui/material_ui.dart';

import '../model/sale.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import '../shared/formatters.dart';
import 'app_shell.dart';
import 'new_sale.dart';
import 'owner_inventory.dart';
import 'transaction_details.dart';

class OwnerSalesScreen extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;
  final bool embedded;

  const OwnerSalesScreen({
    super.key,
    required this.inventory,
    required this.sales,
    this.embedded = false,
  });

  @override
  State<OwnerSalesScreen> createState() => _OwnerSalesScreenState();
}

class _OwnerSalesScreenState extends State<OwnerSalesScreen> {
  final List<String> _filters = ['Today', 'Yesterday', 'All'];
  String _selectedFilter = 'Today';

  List<Sale> _filteredSales() {
    final all = widget.sales.sales;
    final now = DateTime.now();
    if (_selectedFilter == 'Today') {
      return all.where((sale) {
        return sale.completedAt.year == now.year &&
            sale.completedAt.month == now.month &&
            sale.completedAt.day == now.day;
      }).toList();
    }
    if (_selectedFilter == 'Yesterday') {
      final yesterday = now.subtract(const Duration(days: 1));
      return all.where((sale) {
        return sale.completedAt.year == yesterday.year &&
            sale.completedAt.month == yesterday.month &&
            sale.completedAt.day == yesterday.day;
      }).toList();
    }
    return all;
  }

  int _totalRevenueCents(List<Sale> sales) {
    int total = 0;
    for (final sale in sales) {
      total += sale.totalCents;
    }
    return total;
  }

  void _onNavTap(int index) {
    if (index == 2) {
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
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        tabRoute(
          OwnerInventoryScreen(
            inventory: widget.inventory,
            sales: widget.sales,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final salesList = _filteredSales();
    final totalCents = _totalRevenueCents(salesList);
    final summaryLabel = _selectedFilter == 'Today'
        ? "TODAY'S REVENUE · ALL SHOPS"
        : _selectedFilter == 'Yesterday'
        ? "YESTERDAY'S REVENUE · ALL SHOPS"
        : 'TOTAL REVENUE · ALL SHOPS';

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sales',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summaryLabel,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatMoney(totalCents),
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Shop 1 ${formatMoney(totalCents)}  ·  Shop 2 \$0.00',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: _filters.map((filter) {
              final selected = filter == _selectedFilter;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: filter == _filters.last ? 0 : 10,
                  ),
                  child: InkWell(
                    onTap: () => setState(() => _selectedFilter = filter),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      height: 32,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: selected
                            ? null
                            : Border.all(color: AppColors.border),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        filter,
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: salesList.isEmpty
                ? const Center(
                    child: Text(
                      'No sales yet for this filter',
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
                      return _buildSaleRow(salesList[index]);
                    },
                  ),
          ),
        ],
      ),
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
            AppBottomNav(isOwner: true, currentIndex: 2, onTap: _onNavTap),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleRow(Sale sale) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          tabRoute(
            TransactionDetailsScreen(
              inventory: widget.inventory,
              sales: widget.sales,
              sale: sale,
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
                    '#${sale.id} · Shop 1',
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatDate(sale.completedAt)} · Cash',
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
}
