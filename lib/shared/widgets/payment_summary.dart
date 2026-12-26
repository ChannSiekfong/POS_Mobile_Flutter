import 'package:material_ui/material_ui.dart';

import '../../ui/app_shell.dart';
import '../formatters.dart';

class PaymentSummary extends StatelessWidget {
  final int totalCents;
  final int cashReceivedCents;
  final int changeCents;

  const PaymentSummary({
    super.key,
    required this.totalCents,
    required this.cashReceivedCents,
    required this.changeCents,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              formatMoney(totalCents),
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Cash received',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            Text(
              formatMoney(cashReceivedCents),
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Change',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              formatMoney(changeCents),
              style: const TextStyle(
                color: AppColors.success,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
