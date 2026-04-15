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
import 'package:pos_flutter/ui/features/checkout/widgets/amount_entry_dialog.dart';
import 'package:pos_flutter/ui/features/checkout/widgets/payment_list.dart';
import 'package:pos_flutter/ui/features/checkout/widgets/success_summary.dart';
import 'package:pos_flutter/core/services/pdf_service.dart';
import 'package:pos_flutter/core/services/share_service.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  Future<void> _handleShare(BuildContext context, SaleState state) async {
    if (state.lastSaleId == null) return;

    final pdfService = PDFService();
    final shareService = ShareService();

    try {
      final pdfData = await pdfService.generateReceipt(
        saleId: state.lastSaleId!,
        items: state.items,
        payments: state.payments,
        totalCents: state.totalCents,
      );

      await shareService.shareFile(pdfData, 'ticket-${state.lastSaleId}.pdf');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al compartir: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, state) {
        final isCompleted = state.status == SaleStatus.completed;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: Icon(isCompleted ? Icons.check : Icons.close,
                  color: AppColors.textPrimary),
              onPressed: () {
                if (isCompleted) {
                  context.read<SaleBloc>().add(ClearSale());
                } else {
                  context.read<SaleBloc>().add(CancelCheckout());
                }
                Navigator.of(context).pop();
              },
            ),
            title: Text(
              isCompleted ? 'Venta Finalizada' : 'Pago',
              style: AppTypography.header,
            ),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(24.0),
            child: isCompleted
                ? SuccessSummary(
                    state: state,
                    onNewSale: () {
                      context.read<SaleBloc>().add(ClearSale());
                      Navigator.of(context).pop();
                    },
                    onShare: () => _handleShare(context, state),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSummary(state),
                      const SizedBox(height: 32),
                      Text(
                        'Seleccionar método de pago',
                        style: AppTypography.body
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      _buildPaymentMethods(context, state),
                      const SizedBox(height: 32),
                      Expanded(
                        child: PaymentList(
                          payments: state.payments,
                          onRemove: (index) {
                            context.read<SaleBloc>().add(RemovePayment(index));
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (state.error != null) ...[
                        Text(
                          state.error!,
                          style: AppTypography.muted
                              .copyWith(color: AppColors.error),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                      ],
                      MinimalButton(
                        label: 'CONFIRMAR PAGO',
                        onTap: state.isPaidInFull
                            ? () => context.read<SaleBloc>().add(
                                ConfirmPayment(state.payments.first.method))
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
    final double total = state.totalCents / 100.0;
    final double paid = state.paidCents / 100.0;
    final double remaining = state.remainingCents / 100.0;
    final double change = state.changeCents / 100.0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        children: [
          _buildSummaryRow('Total a pagar', '\$${total.toStringAsFixed(2)}',
              isBold: true),
          if (paid > 0) ...[
            const SizedBox(height: 12),
            _buildSummaryRow('Pagado', '\$${paid.toStringAsFixed(2)}'),
            const Divider(height: 24, color: AppColors.divider),
            if (change > 0)
              _buildSummaryRow(
                'Vuelto',
                '\$${change.toStringAsFixed(2)}',
                color: AppColors.success,
                isBold: true,
              )
            else
              _buildSummaryRow(
                'Restante',
                '\$${remaining.toStringAsFixed(2)}',
                color: remaining > 0 ? AppColors.accent : AppColors.success,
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
        ? AppTypography.header.copyWith(color: color, fontSize: 24)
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
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: PaymentMethod.values.map((method) {
        final isEnabled = state.remainingCents > 0 || method.id == 'cash';

        return IntrinsicWidth(
          child: MinimalButton(
            label: method.name,
            type: MinimalButtonType.outline,
            icon: _getIcon(method.id),
            onTap: isEnabled
                ? () async {
                    final amount = await showDialog<int>(
                      context: context,
                      builder: (context) => AmountEntryDialog(
                        method: method,
                        remainingCents: state.remainingCents,
                      ),
                    );

                    if (amount != null && amount > 0 && context.mounted) {
                      context.read<SaleBloc>().add(
                            AddPayment(
                              Payment(
                                method: method,
                                amountCents: amount,
                              ),
                            ),
                          );
                    }
                  }
                : null,
          ),
        );
      }).toList(),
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
