import 'package:flutter/material.dart';

import 'service/inventory_service.dart';
import 'service/sales_service.dart';
import 'ui/screen/cart.dart';
import 'ui/screen/product.dart';

class RetailApp extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;

  const RetailApp({super.key, required this.inventory, required this.sales});

  @override
  State<RetailApp> createState() => _RetailAppState();
}

class _RetailAppState extends State<RetailApp> {
  String page = 'product';
  List<String> history = [];

  void openPage(String next) {
    setState(() {
      history.add(page);
      page = next;
    });
  }

  void goBack() {
    setState(() {
      if (history.isEmpty) {
        page = 'product';
      } else {
        page = history.removeLast();
      }
    });
  }

  void selectTab(String next) {
    setState(() {
      page = next;
      history.clear();
    });
  }

  Widget currentScreen() {
    if (page == 'product') {
      return ProductScreen(
        inventory: widget.inventory,
        sales: widget.sales,
        onChanged: () {
          setState(() {});
        },
        onCart: () {
          openPage('cart');
        },
      );
    }
    if (page == 'cart') {
      return CartScreen(
        sales: widget.sales,
        onBack: goBack,
        onChanged: () {
          setState(() {});
        },
        onPayment: () {},
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) {
          return PopScope(
            canPop: page == 'product' && history.isEmpty,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                goBack();
              }
            },
            child: Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: KeyedSubtree(
                        key: ValueKey(page),
                        child: currentScreen(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
