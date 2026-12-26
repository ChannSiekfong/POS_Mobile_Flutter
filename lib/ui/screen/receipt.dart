import 'package:flutter/material.dart';

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key});

  // TODO: Pass Sale (and services for starting a new sale)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // TODO: Build dark navy Receipt header
        // TODO: Build receipt paper card with checkmark, receipt ID, and date
        // TODO: Loop through sale.items and display each item row
        // TODO: Show total, cash received, and change
        // TODO: Build bottom "New sale" button
        child: Text('Receipt'),
      ),
    );
  }
}
