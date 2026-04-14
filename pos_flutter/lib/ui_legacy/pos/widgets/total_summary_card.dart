import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/sale_bloc.dart';
import '../../../logic/sale_state.dart';
import '../../widgets/charge_button.dart';

class TotalSummaryCard extends StatelessWidget {
  const TotalSummaryCard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, state) {
        return Card(
          elevation: 4,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildRow('Subtotal', state.subtotalCents),
                const SizedBox(height: 8),
                _buildRow('Impuestos (10%)', state.taxCents),
                const Divider(height: 24),
                _buildRow('Total', state.totalCents, isTotal: true),
                const SizedBox(height: 24),
                const SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ChargeButton(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, int amountCents, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 20 : 15,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? Colors.black : Colors.grey.shade600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '\$${(amountCents / 100).toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isTotal ? 24 : 16,
            fontWeight: FontWeight.bold,
            color: isTotal ? Colors.blue.shade800 : Colors.black87,
          ),
        ),
      ],
    );
  }
}
