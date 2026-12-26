import 'package:flutter/material.dart';

String money(int cents) {
  return '\$${(cents / 100).toStringAsFixed(2)}';
}

int? parseMoney(String text) {
  String value = text.trim();
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(value)) {
    return null;
  }
  List<String> parts = value.split('.');
  int dollars = int.tryParse(parts[0]) ?? -1;
  if (dollars < 0) {
    return null;
  }
  int cents = 0;
  if (parts.length > 1) {
    cents = int.parse(parts[1].padRight(2, '0'));
  }
  return dollars * 100 + cents;
}

String errorText(Object error) {
  return error.toString().replaceFirst('Exception: ', '');
}

class QuantitySelector extends StatelessWidget {
  final int quantity;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;

  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(onPressed: onDecrease, icon: const Icon(Icons.remove)),
        Text('$quantity'),
        IconButton(onPressed: onIncrease, icon: const Icon(Icons.add)),
      ],
    );
  }
}

class PaymentSummary extends StatelessWidget {
  final int total;
  final int? cashReceived;
  final int? change;

  const PaymentSummary({
    super.key,
    required this.total,
    this.cashReceived,
    this.change,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Total: ${money(total)}'),
        if (cashReceived != null)
          Text('Cash received: ${money(cashReceived!)}'),
        if (change != null) Text('Change: ${money(change!)}'),
      ],
    );
  }
}
