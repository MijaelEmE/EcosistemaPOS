import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/models/payment_method.dart';
import 'package:pos_flutter/logic/models/payment.dart';
import 'package:pos_flutter/ui/core/colors.dart';
import 'package:pos_flutter/ui/core/typography.dart';
import 'package:pos_flutter/ui/shared/widgets/minimal_button.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SaleBloc, SaleState>(
      listener: (context, state) {
        if (state.status == SaleStatus.completed) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Venta completada con éxito'),
              backgroundColor: AppColors.success,
            ),
          );
          context.read<SaleBloc>().add(ClearSale());
          Navigator.of(context).pop();
        } else if (state.status == SaleStatus.failure && state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error!),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: AppColors.textPrimary),
              onPressed: () {
                context.read<SaleBloc>().add(CancelCheckout());
                Navigator.of(context).pop();
              },
            ),
            title: Text(
              'Pago',
              style: AppTypography.header,
            ),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSummary(state),
                const SizedBox(height: 32),
                Text(
                  'Método de pago',
                  style:
                      AppTypography.body.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildPaymentMethods(context, state),
                const Spacer(),
                if (state.payments.isNotEmpty) ...[
                  Text(
                    'Pagos realizados',
                    style: AppTypography.muted,
                  ),
                  const SizedBox(height: 8),
                  ...state.payments.asMap().entries.map((entry) {
                    final index = entry.key;
                    final payment = entry.value;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(payment.method.displayName),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '\$${(payment.amountCents / 100).toStringAsFixed(2)}',
                            style: AppTypography.body
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                color: Colors.red),
                            onPressed: () {
                              context
                                  .read<SaleBloc>()
                                  .add(RemovePayment(index));
                            },
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 16),
                ],
                MinimalButton(
                  label: 'CONFIRMAR PAGO',
                  onTap: state.isPaidInFull
                      ? () => context
                          .read<SaleBloc>()
                          .add(ConfirmPayment(state.payments.first.method))
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummary(SaleState state) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildSummaryRow(
              'Total', '\$${(state.totalCents / 100).toStringAsFixed(2)}',
              isBold: true),
          if (state.paidCents > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow(
                'Pagado', '\$${(state.paidCents / 100).toStringAsFixed(2)}'),
            const Divider(height: 24),
            _buildSummaryRow(
              'Restante',
              '\$${(state.remainingCents / 100).toStringAsFixed(2)}',
              color: AppColors.accent,
              isBold: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isBold = false, Color? color}) {
    final style = isBold
        ? AppTypography.header.copyWith(color: color)
        : AppTypography.body.copyWith(color: color);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }

  Widget _buildPaymentMethods(BuildContext context, SaleState state) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.5,
      children: PaymentMethod.values.map((method) {
        return MinimalButton(
          label: method.displayName,
          type: MinimalButtonType.outline,
          onTap: state.remainingCents > 0
              ? () {
                  context.read<SaleBloc>().add(
                        AddPayment(
                          Payment(
                            method: method,
                            amountCents: state.remainingCents,
                          ),
                        ),
                      );
                }
              : null,
        );
      }).toList(),
    );
  }
}
