import 'package:flutter/material.dart';

import 'model/product.dart';
import 'service/inventory_service.dart';
import 'service/sales_service.dart';
import 'model/sale.dart';
import 'shared/widgets/app_widgets.dart';
import 'ui/screen/add_product.dart';
import 'ui/screen/inventory.dart';
import 'ui/screen/product.dart';
import 'ui/screen/cart.dart';
import 'ui/screen/payment.dart';
import 'ui/screen/receipt.dart';

class RetailApp extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;

  const RetailApp({super.key, required this.inventory, required this.sales});

  @override
  State<RetailApp> createState() => _RetailAppState();
}

class _RetailAppState extends State<RetailApp> {
  String page = 'inventory';

  List<String> history = [];
  Product? selectedProduct;
  Sale? selectedSale;

  void openPage(String next) {
    setState(() {
      history.add(page);
      page = next;
    });
  }

  void goBack() {
    setState(() {
      if (history.isEmpty) {
        page = 'inventory';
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
    if (page == 'inventory') {
      return InventoryScreen(
        inventory: widget.inventory,
        onAdd: () {
          selectedProduct = null;
          openPage('productForm');
        },
        onEdit: (product) {
          selectedProduct = product;
          openPage('productForm');
        },
      );
    }
    if (page == 'productForm') {
      return AddProductScreen(
        inventory: widget.inventory,
        product: selectedProduct,
        onSaved: goBack,
        onBack: goBack,
      );
    }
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
        onPayment: () {
          openPage('payment');
        },
      );
    }
    if (page == 'payment') {
      return PaymentScreen(
        sales: widget.sales,
        onBack: goBack,
        onComplete: (sale) {
          setState(() {
            selectedSale = sale;
            page = 'receipt';
            history.clear();
          });
        },
      );
    }
    if (page == 'receipt') {
      return ReceiptScreen(
        sale: selectedSale!,
        onNewSale: () {
          selectTab('product');
        },
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    String selectedTab = 'product';
    if (page == 'inventory' || page == 'productForm') {
      selectedTab = 'inventory';
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) {
          return PopScope(
            canPop: page == 'inventory' && history.isEmpty,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                goBack();
              }
            },
            child: Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    const OwnerHeader(),
                    Expanded(
                      child: KeyedSubtree(
                        key: ValueKey(page),
                        child: currentScreen(),
                      ),
                    ),
                    if (MediaQuery.viewInsetsOf(context).bottom == 0)
                      AppBottomNavigation(
                        selectedTab: selectedTab,
                        onSelected: selectTab,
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
