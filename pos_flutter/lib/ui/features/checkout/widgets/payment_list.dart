import 'package:flutter/material.dart';
import 'package:pos_flutter/logic/models/payment.dart';
import 'package:pos_flutter/ui/core/colors.dart';
import 'package:pos_flutter/ui/core/typography.dart';

class PaymentList extends StatelessWidget {
  final List<Payment> payments;
  final Function(int) onRemove;

  const PaymentList({
    super.key,
    required this.payments,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border, width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'No hay pagos registrados',
            style: AppTypography.muted,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Pagos realizados',
          style: AppTypography.muted,
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: payments.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final payment = payments[index];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getIcon(payment.method.id),
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payment.method.name,
                          style: AppTypography.body
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (payment.method.id == 'cash')
                          Text(
                            'Efectivo',
                            style: AppTypography.muted.copyWith(fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${(payment.amountCents / 100).toStringAsFixed(2)}',
                    style: AppTypography.body
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => onRemove(index),
                    icon: const Icon(Icons.close,
                        size: 20, color: AppColors.error),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  IconData _getIcon(String id) {
    switch (id) {
      case 'cash':
        return Icons.payments_outlined;
      case 'card':
        return Icons.credit_card_outlined;
      case 'wallet':
        return Icons.account_balance_wallet_outlined;
      case 'credit':
        return Icons.timer_outlined;
      default:
        return Icons.help_outline;
    }
  }
}
