import 'package:flutter/material.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/ui/core/colors.dart';
import 'package:pos_flutter/ui/core/typography.dart';
import 'package:pos_flutter/ui/shared/widgets/minimal_button.dart';

class SuccessSummary extends StatelessWidget {
  final SaleState state;
  final VoidCallback onNewSale;
  final VoidCallback onShare;

  const SuccessSummary({
    super.key,
    required this.state,
    required this.onNewSale,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final double total = state.totalCents / 100.0;
    final double change = state.changeCents / 100.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.check_circle_outline,
          color: AppColors.success,
          size: 80,
        ),
        const SizedBox(height: 24),
        Text(
          '¡Venta Exitosa!',
          style: AppTypography.display,
        ),
        const SizedBox(height: 48),
        _buildSummaryRow('Total cobrado', '\$${total.toStringAsFixed(2)}'),
        if (change > 0) ...[
          const SizedBox(height: 16),
          _buildSummaryRow(
            'Vuelto a entregar',
            '\$${change.toStringAsFixed(2)}',
            valueColor: AppColors.success,
            isBold: true,
          ),
        ],
        const Spacer(),
        MinimalButton(
          label: 'COMPARTIR TICKET',
          type: MinimalButtonType.outline,
          icon: Icons.share_outlined,
          onTap: onShare,
        ),
        const SizedBox(height: 16),
        MinimalButton(
          label: 'NUEVA VENTA',
          onTap: onNewSale,
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {Color? valueColor, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.body),
        Text(
          value,
          style: AppTypography.header.copyWith(
            color: valueColor,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            fontSize: isBold ? 24 : 20,
          ),
        ),
      ],
    );
  }
}
