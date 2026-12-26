import 'package:flutter/material.dart';

class OwnerHeader extends StatelessWidget {
  const OwnerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text('RetailPOS'), Text('Business Owner')],
          ),
          const Text('Shop 1'),
        ],
      ),
    );
  }
}

class AppBottomNavigation extends StatelessWidget {
  final String selectedTab;
  final void Function(String) onSelected;

  const AppBottomNavigation({
    super.key,
    required this.selectedTab,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    int index = 0;
    if (selectedTab == 'inventory') {
      index = 1;
    }
    return BottomNavigationBar(
      currentIndex: index,
      onTap: (value) {
        if (value == 0) {
          onSelected('product');
        } else if (value == 1) {
          onSelected('inventory');
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart_outlined),
          label: 'Product',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inventory_2_outlined),
          label: 'Inventory',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Sales'),
      ],
    );
  }
}
