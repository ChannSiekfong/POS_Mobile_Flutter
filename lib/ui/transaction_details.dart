import 'package:material_ui/material_ui.dart';

import '../model/sale.dart';
import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import '../shared/formatters.dart';
import '../shared/widgets/common_widgets.dart';
import '../shared/widgets/payment_summary.dart';
import 'app_shell.dart';
import 'receipt.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final InventoryService inventory;
  final SalesService sales;
  final Sale sale;

  const TransactionDetailsScreen({
    super.key,
    required this.inventory,
    required this.sales,
    required this.sale,
  });

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textDark,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(roleLabel: 'Business Owner', sales: sales),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BackTitleRow(title: 'Transaction details'),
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
                        children: [
                          _infoRow('Receipt', '#${sale.id}'),
                          const SizedBox(height: 8),
                          _infoRow(
                            'Date',
                            formatDate(sale.completedAt, includeTime: false),
                          ),
                          const SizedBox(height: 8),
                          _infoRow('Payment', 'Cash'),
                          const SizedBox(height: 8),
                          _infoRow(
                            'Status',
                            'Completed',
                            valueColor: AppColors.success,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Purchased items',
                      style: TextStyle(
                        color: AppColors.textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...sale.items.map((item) {
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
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
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: PaymentSummary(
                        totalCents: sale.totalCents,
                        cashReceivedCents: sale.cashReceivedCents,
                        changeCents: sale.changeCents,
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
                label: 'Open receipt',
                onPressed: () {
                  Navigator.push(
                    context,
                    tabRoute(
                      ReceiptScreen(
                        inventory: inventory,
                        sales: sales,
                        sale: sale,
                        isOwner: true,
                        fromHistory: true,
                      ),
                    ),
                  );
                },
              ),
            ),
            AppBottomNav(
              isOwner: true,
              currentIndex: 2,
              onTap: (index) {
                if (index == 2) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacement(
                    context,
                    tabRoute(
                      OwnerHomeScreen(
                        inventory: inventory,
                        sales: sales,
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
}
