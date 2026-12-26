import 'package:flutter/material.dart';

import '../../model/sale.dart';
import '../../service/sales_service.dart';
import '../../shared/widgets/pos_widgets.dart';

class PaymentScreen extends StatefulWidget {
  final SalesService sales;
  final VoidCallback onBack;
  final void Function(Sale) onComplete;

  const PaymentScreen({
    super.key,
    required this.sales,
    required this.onBack,
    required this.onComplete,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final cashController = TextEditingController();
  String? message;
  bool submitting = false;

  @override
  void dispose() {
    cashController.dispose();
    super.dispose();
  }

  void completeSale() {
    if (submitting) {
      return;
    }
    int? cash = parseMoney(cashController.text);
    if (cash == null) {
      setState(() {
        message = 'Enter a valid cash amount';
      });
      return;
    }
    if (cash < widget.sales.cart.totalCents) {
      setState(() {
        message = 'Not enough cash';
      });
      return;
    }
    setState(() {
      submitting = true;
    });
    try {
      Sale sale = widget.sales.checkout(cashReceivedCents: cash);
      widget.onComplete(sale);
    } catch (error) {
      setState(() {
        submitting = false;
        message = errorText(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    int total = widget.sales.cart.totalCents;
    int? cash = parseMoney(cashController.text);
    int change = 0;
    if (cash != null && cash >= total) {
      change = cash - total;
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextButton(onPressed: widget.onBack, child: const Text('Back to cart')),
        const Text('Payment'),
        Text('Total: ${money(total)}'),
        TextField(
          controller: cashController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Cash received',
            errorText: message,
          ),
          onChanged: (value) {
            setState(() {
              message = null;
            });
          },
        ),
        Wrap(
          children: [
            for (int amount in [total, 1000, 2000, 5000])
              TextButton(
                onPressed: () {
                  setState(() {
                    cashController.text = (amount / 100).toStringAsFixed(2);
                    message = null;
                  });
                },
                child: Text(amount == total ? 'Exact' : money(amount)),
              ),
          ],
        ),
        Text('Change: ${money(change)}'),
        ElevatedButton(
          onPressed: submitting || widget.sales.cart.isEmpty
              ? null
              : completeSale,
          child: const Text('Complete sale'),
        ),
      ],
    );
  }
}
