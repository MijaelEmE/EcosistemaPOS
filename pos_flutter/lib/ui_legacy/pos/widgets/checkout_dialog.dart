import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/sale_bloc.dart';
import '../../../logic/sale_state.dart';
import '../../../logic/sale_event.dart';
import '../../../logic/models/payment_method.dart';
import '../../../logic/models/payment.dart';
import '../../style/app_style.dart';
import 'payment_selector.dart';

class CheckoutDialog extends StatelessWidget {
  const CheckoutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, state) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: 600,
            padding: const EdgeInsets.all(AppStyle.spaceL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Finalizar Venta',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        context.read<SaleBloc>().add(CancelCheckout());
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppStyle.spaceL),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SummaryRow(
                            label: "Total:",
                            value: state.totalCents,
                            isBold: true,
                          ),
                          _SummaryRow(
                            label: "Pagado:",
                            value: state.paidCents,
                            color: AppStyle.successGreen,
                          ),
                          _SummaryRow(
                            label: "Pendiente:",
                            value: state.remainingCents,
                            color: AppStyle.dangerRed,
                            isBold: true,
                          ),
                          const Divider(height: 32),
                          const Text(
                            "Método de Pago",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: AppStyle.spaceM),
                          PaymentMethodSelector(
                            onSelected: (method) {
                              _showPaymentInputDialog(
                                  context, method, state.remainingCents);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppStyle.spaceXL),
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            "Pagos",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: AppStyle.spaceM),
                          Container(
                            height: 300,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: state.payments.isEmpty
                                ? const Center(child: Text("Sin pagos"))
                                : ListView.builder(
                                    padding:
                                        const EdgeInsets.all(AppStyle.spaceS),
                                    itemCount: state.payments.length,
                                    itemBuilder: (context, index) {
                                      final payment = state.payments[index];
                                      return Card(
                                        child: ListTile(
                                          title:
                                              Text(payment.method.displayName),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                  '\$${(payment.amountCents / 100).toStringAsFixed(2)}'),
                                              IconButton(
                                                icon: const Icon(
                                                    Icons.delete_outline,
                                                    color: AppStyle.dangerRed),
                                                onPressed: () {
                                                  context.read<SaleBloc>().add(
                                                      RemovePayment(index));
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppStyle.spaceXL),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        context.read<SaleBloc>().add(CancelCheckout());
                        Navigator.pop(context);
                      },
                      child: const Text("CANCELAR"),
                    ),
                    const SizedBox(width: AppStyle.spaceM),
                    ElevatedButton(
                      onPressed: state.isPaidInFull
                          ? () {
                              context.read<SaleBloc>().add(
                                  ConfirmPayment(state.payments.first.method));
                              Navigator.pop(context);
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppStyle.successGreen,
                        minimumSize: const Size(200, 64),
                      ),
                      child: const Text(
                        'FINALIZAR',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPaymentInputDialog(
      BuildContext context, PaymentMethod method, int remainingCents) {
    final TextEditingController controller =
        TextEditingController(text: (remainingCents / 100).toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Pago con ${method.displayName}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Monto a pagar:"),
            TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                prefixText: "\$ ",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCELAR"),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text) ?? 0;
              if (amount > 0) {
                context.read<SaleBloc>().add(AddPayment(Payment(
                      method: method,
                      amountCents: (amount * 100).round(),
                    )));
                Navigator.pop(context);
              }
            },
            child: const Text("AGREGAR"),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final int value;
  final Color? color;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            '\$${(value / 100).toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
