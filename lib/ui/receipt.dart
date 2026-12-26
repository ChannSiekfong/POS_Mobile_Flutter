import 'package:material_ui/material_ui.dart';

import '../model/sale.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import '../shared/formatters.dart';
import '../shared/widgets/common_widgets.dart';
import '../shared/widgets/payment_summary.dart';
import 'app_shell.dart';
import 'new_sale.dart';

class ReceiptScreen extends StatelessWidget {
  final InventoryService inventory;
  final SalesService sales;
  final Sale sale;
  final bool isOwner;
  final bool fromHistory;

  const ReceiptScreen({
    super.key,
    required this.inventory,
    required this.sales,
    required this.sale,
    this.isOwner = false,
    this.fromHistory = false,
  });

  void _startNewSale(BuildContext context) {
    Navigator.pushReplacement(
      context,
      tabRoute(
        isOwner
            ? OwnerHomeScreen(inventory: inventory, sales: sales, initialTab: 0)
            : NewSaleScreen(inventory: inventory, sales: sales, isOwner: false),
      ),
    );
  }

  void _viewReceipts(BuildContext context) {
    if (isOwner) {
      Navigator.pushReplacement(
        context,
        tabRoute(
          OwnerHomeScreen(inventory: inventory, sales: sales, initialTab: 2),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        tabRoute(
          NewSaleScreen(
            inventory: inventory,
            sales: sales,
            isOwner: false,
            initialTab: 1,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F0EA),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 84,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              color: AppColors.navy,
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      if (fromHistory && Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        _viewReceipts(context);
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: const SizedBox(
                      width: 34,
                      height: 44,
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Receipt',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          isOwner ? 'Business Owner' : 'Employee · Cashier',
                          style: const TextStyle(
                            color: Color(0xFFCDDAE9),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navyLight,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      'Shop 1',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'RetailPOS',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.successSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: AppColors.success,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Payment complete',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Receipt #${sale.id}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatDate(sale.completedAt),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 10),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ITEM',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            'AMOUNT',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...sale.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.productName,
                                      style: const TextStyle(
                                        color: AppColors.textDark,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.quantity} × ${formatMoney(item.unitPriceCents)}',
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                formatMoney(item.totalCents),
                                style: const TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 4),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 10),
                      PaymentSummary(
                        totalCents: sale.totalCents,
                        cashReceivedCents: sale.cashReceivedCents,
                        changeCents: sale.changeCents,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 10),
                      const Text(
                        'Thank you for shopping with us.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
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
                  PrimaryButton(
                    label: 'New sale',
                    onPressed: () => _startNewSale(context),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _viewReceipts(context),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 20),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'View recent receipts',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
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
