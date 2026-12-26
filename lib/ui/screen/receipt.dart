import 'package:flutter/material.dart';

import '../../model/sale.dart';
import '../../model/sale_item.dart';
import '../../shared/widgets/pos_widgets.dart';

class ReceiptScreen extends StatelessWidget {
  final Sale sale;
  final VoidCallback onNewSale;

  const ReceiptScreen({super.key, required this.sale, required this.onNewSale});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Receipt'),
        Text(sale.id),
        Text(
          '${sale.completedAt.day}/${sale.completedAt.month}/${sale.completedAt.year}',
        ),
        for (SaleItem item in sale.items)
          ListTile(
            title: Text(item.productName),
            subtitle: Text('${item.quantity} x ${money(item.unitPriceCents)}'),
            trailing: Text(money(item.totalCents)),
          ),
        PaymentSummary(
          total: sale.totalCents,
          cashReceived: sale.cashReceivedCents,
          change: sale.changeCents,
        ),
        ElevatedButton(onPressed: onNewSale, child: const Text('New sale')),
      ],
    );
  }
}
