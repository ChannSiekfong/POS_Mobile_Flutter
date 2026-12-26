import 'package:flutter/material.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  // TODO: Pass InventoryService and SalesService
  // TODO: Add cash input TextEditingController
  // TODO: Calculate change due from totalCents
  // TODO: Validate empty, negative, non-numeric, or insufficient cash
  // TODO: Call sales.checkout() and navigate to ReceiptScreen

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // TODO: Build header and back button row
        // TODO: Build total to pay card
        // TODO: Build cash input field and quick amount buttons (Exact, $10, $20, $50)
        // TODO: Build change to return card
        // TODO: Build bottom "Complete sale" button
        child: Text('Payment'),
      ),
    );
  }
}
