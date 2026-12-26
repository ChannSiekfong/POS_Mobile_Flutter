import 'package:material_ui/material_ui.dart';

import '../service/inventory_service.dart';
import '../service/sales_service.dart';
import '../shared/formatters.dart';
import '../shared/widgets/common_widgets.dart';
import 'app_shell.dart';
import 'receipt.dart';

class CashPaymentScreen extends StatefulWidget {
  final InventoryService inventory;
  final SalesService sales;
  final bool isOwner;

  const CashPaymentScreen({
    super.key,
    required this.inventory,
    required this.sales,
    this.isOwner = false,
  });

  @override
  State<CashPaymentScreen> createState() => _CashPaymentScreenState();
}

class _CashPaymentScreenState extends State<CashPaymentScreen> {
  final TextEditingController _cashController = TextEditingController();
  String? _selectedQuickOption;
  String? _errorMessage;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _cashController.text = (widget.sales.cart.totalCents / 100).toStringAsFixed(
      2,
    );
    _selectedQuickOption = 'Exact';
  }

  @override
  void dispose() {
    _cashController.dispose();
    super.dispose();
  }

  int? _parseCashCents() {
    final text = _cashController.text.trim();
    if (text.isEmpty) {
      return null;
    }
    final amount = double.tryParse(text);
    if (amount == null || amount < 0) {
      return null;
    }
    return (amount * 100).round();
  }

  void _selectQuickAmount(String label, int cents) {
    setState(() {
      _selectedQuickOption = label;
      _cashController.text = (cents / 100).toStringAsFixed(2);
      _errorMessage = null;
    });
  }

  void _completeSale() {
    final text = _cashController.text.trim();
    if (text.isEmpty) {
      setState(() => _errorMessage = 'Please enter the cash received amount.');
      return;
    }
    final parsed = double.tryParse(text);
    if (parsed == null) {
      setState(() => _errorMessage = 'Please enter a valid number.');
      return;
    }
    if (parsed < 0) {
      setState(() => _errorMessage = 'Cash received cannot be negative.');
      return;
    }
    final cashCents = (parsed * 100).round();
    final totalCents = widget.sales.cart.totalCents;
    if (cashCents < totalCents) {
      setState(() {
        _errorMessage =
            'Cash received is short by ${formatMoney(totalCents - cashCents)}.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final sale = widget.sales.checkout(cashReceivedCents: cashCents);
      Navigator.pushAndRemoveUntil(
        context,
        tabRoute(
          ReceiptScreen(
            inventory: widget.inventory,
            sales: widget.sales,
            sale: sale,
            isOwner: widget.isOwner,
          ),
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      setState(() {
        _submitting = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalCents = widget.sales.cart.totalCents;
    final cashCents = _parseCashCents();
    final changeCents = cashCents != null && cashCents >= totalCents
        ? cashCents - totalCents
        : 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              roleLabel: widget.isOwner
                  ? 'Business Owner'
                  : 'Employee · Cashier',
              sales: widget.sales,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BackTitleRow(title: 'Cash payment'),
                    const SizedBox(height: 12),
                    _summaryBox(
                      bgColor: AppColors.primarySoft,
                      labelColor: AppColors.primary,
                      valueColor: AppColors.textDark,
                      label: 'TOTAL TO PAY',
                      value: formatMoney(totalCents),
                      valueSize: 32,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Cash received (\$)',
                      style: TextStyle(
                        color: AppColors.textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 54,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      alignment: Alignment.center,
                      child: TextField(
                        controller: _cashController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) {
                          setState(() {
                            _selectedQuickOption = null;
                            _errorMessage = null;
                          });
                        },
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: '0.00',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Quick amounts',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _quickCashButton('Exact', totalCents),
                        const SizedBox(width: 8),
                        _quickCashButton('\$10', 1000),
                        const SizedBox(width: 8),
                        _quickCashButton('\$20', 2000),
                        const SizedBox(width: 8),
                        _quickCashButton('\$50', 5000),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _summaryBox(
                      bgColor: AppColors.successSoft,
                      labelColor: AppColors.success,
                      valueColor: AppColors.success,
                      label: 'CHANGE TO RETURN',
                      value: formatMoney(changeCents),
                      valueSize: 28,
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      ErrorBanner(message: _errorMessage!),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                children: [
                  PrimaryButton(
                    label: 'Complete sale',
                    onPressed: _submitting ? null : _completeSale,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Cash payment · Saved on this device',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryBox({
    required Color bgColor,
    required Color labelColor,
    required Color valueColor,
    required String label,
    required String value,
    required double valueSize,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: labelColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: valueSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickCashButton(String label, int cents) {
    final selected = _selectedQuickOption == label;
    return Expanded(
      child: InkWell(
        onTap: () => _selectQuickAmount(label, cents),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: selected ? null : Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textDark,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
