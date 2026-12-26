import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_mobile/app.dart';
import 'package:pos_mobile/data/sample_products.dart';
import 'package:pos_mobile/service/inventory_service.dart';
import 'package:pos_mobile/service/sales_service.dart';

void main() {
  testWidgets('keeps sales navigation disabled', (tester) async {
    InventoryService inventory = InventoryService();
    SalesService sales = SalesService(inventory: inventory);

    await tester.pumpWidget(RetailApp(inventory: inventory, sales: sales));
    await tester.tap(find.text('Product'));
    await tester.pumpAndSettle();
    expect(find.text('Products'), findsOneWidget);
    await tester.tap(find.text('Sales'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Products'), findsOneWidget);
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    expect(find.text('Add product'), findsOneWidget);
  });

  testWidgets('completes a cash sale from the product screen', (tester) async {
    InventoryService inventory = InventoryService();
    loadSampleProducts(inventory);
    SalesService sales = SalesService(inventory: inventory);

    await tester.pumpWidget(RetailApp(inventory: inventory, sales: sales));
    await tester.tap(find.text('Product'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('View cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Proceed to payment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exact'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();

    expect(find.text('Receipt'), findsOneWidget);
    expect(sales.sales.length, 1);
    expect(inventory.getProduct('BEV-001').stockQuantity, 23);
    expect(sales.cart.isEmpty, true);
  });

  testWidgets('adds a product to inventory', (tester) async {
    InventoryService inventory = InventoryService();
    SalesService sales = SalesService(inventory: inventory);

    await tester.pumpWidget(RetailApp(inventory: inventory, sales: sales));
    await tester.tap(find.text('Add product'));
    await tester.pumpAndSettle();

    List<Finder> fields = [
      find.byType(TextFormField).at(0),
      find.byType(TextFormField).at(1),
      find.byType(TextFormField).at(2),
    ];
    await tester.enterText(fields[0], 'Tea');
    await tester.enterText(fields[1], '1.25');
    await tester.enterText(fields[2], '5');
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beverages').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save product'));
    await tester.pumpAndSettle();

    expect(inventory.products.length, 1);
    expect(find.text('Tea'), findsOneWidget);
  });
}
