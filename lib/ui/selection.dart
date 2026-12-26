import 'package:material_ui/material_ui.dart';

import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import '../shared/widgets/common_widgets.dart';
import 'app_shell.dart';
import 'new_sale.dart';

class RoleSelectionScreen extends StatelessWidget {
  final InventoryService inventory;
  final SalesService sales;

  const RoleSelectionScreen({
    super.key,
    required this.inventory,
    required this.sales,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(28, 60, 28, 36),
            color: AppColors.navy,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.navyLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.storefront_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'RetailPOS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your shop, ready for the day.',
                  style: TextStyle(color: Color(0xFFD8E5F3), fontSize: 16),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose your role',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Select how you will use RetailPOS.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  _roleCard(
                    icon: Icons.person_outline,
                    iconBg: AppColors.primarySoft,
                    iconColor: AppColors.primary,
                    title: 'Employee',
                    subtitle: 'Cashier',
                    description: 'Process sales, take payments, and view recent receipts.',
                    buttonText: 'Continue as employee',
                    onTap: () {
                      RoleCarts.load(sales, isOwner: false);
                      Navigator.push(
                        context,
                        tabRoute(
                          NewSaleScreen(inventory: inventory, sales: sales),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _roleCard(
                    icon: Icons.storefront_outlined,
                    iconBg: AppColors.successSoft,
                    iconColor: AppColors.success,
                    title: 'Business Owner',
                    subtitle: null,
                    description: 'Manage products, stock, sales, and checkout.',
                    buttonText: 'Continue as owner',
                    onTap: () {
                      RoleCarts.load(sales, isOwner: true);
                      Navigator.push(
                        context,
                        tabRoute(
                          OwnerHomeScreen(
                            inventory: inventory,
                            sales: sales,
                            initialTab: 1,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 36),
                  const Center(
                    child: Text(
                      'You can switch roles from the top bar.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String? subtitle,
    required String description,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: buttonText, onPressed: onTap),
        ],
      ),
    );
  }
}
