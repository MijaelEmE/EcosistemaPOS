import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/sale_bloc.dart';
import '../../../logic/sale_state.dart';
import '../../../logic/sale_event.dart';
import '../../../logic/models/payment_method.dart';
import '../../../logic/models/payment.dart';
import '../style/app_style.dart';
import 'widgets/payment_selector.dart';

class CheckoutView extends StatelessWidget {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, state) {
        final total = state.totalCents / 100.0;
        final paid = state.paidCents / 100.0;
        final remaining = state.remainingCents / 100.0;

        return PopScope(
          canPop: false,
          onPopInvoked: (didPop) {
            if (didPop) return;
            context.read<SaleBloc>().add(CancelCheckout());
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Confirmar Pago'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  context.read<SaleBloc>().add(CancelCheckout());
                },
              ),
            ),
            body: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppStyle.spaceM),
                  color: Colors.white,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total a pagar:',
                              style: TextStyle(fontSize: 18)),
                          Text(
                            '\$${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppStyle.spaceS),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Pendiente:',
                              style: TextStyle(
                                  fontSize: 18, color: AppStyle.dangerRed)),
                          Text(
                            '\$${remaining.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppStyle.dangerRed),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: state.payments.isEmpty
                      ? const Center(child: Text("No hay pagos registrados"))
                      : ListView.builder(
                          padding: const EdgeInsets.all(AppStyle.spaceM),
                          itemCount: state.payments.length,
                          itemBuilder: (context, index) {
                            final payment = state.payments[index];
                            return Card(
                              margin: const EdgeInsets.only(
                                  bottom: AppStyle.spaceS),
                              child: ListTile(
                                leading:
                                    Icon(_getIconForMethod(payment.method)),
                                title: Text(payment.method.displayName),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '\$${(payment.amountCents / 100).toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: AppStyle.dangerRed),
                                      onPressed: () {
                                        context
                                            .read<SaleBloc>()
                                            .add(RemovePayment(index));
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const Divider(height: 1),
                Container(
                  padding: const EdgeInsets.all(AppStyle.spaceM),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        "Agregar Pago",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: AppStyle.spaceS),
                      PaymentMethodSelector(
                        onSelected: (method) {
                          _showPaymentInputDialog(
                              context, method, state.remainingCents);
                        },
                      ),
                      const SizedBox(height: AppStyle.spaceM),
                      ElevatedButton(
                        onPressed: state.isPaidInFull
                            ? () {
                                context.read<SaleBloc>().add(ConfirmPayment(
                                    state.payments.first.method));
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppStyle.successGreen,
                          minimumSize: const Size.fromHeight(64),
                        ),
                        child: const Text(
                          'FINALIZAR VENTA',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                    ],
                  ),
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

  IconData _getIconForMethod(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return Icons.payments_outlined;
      case PaymentMethod.card:
        return Icons.credit_card_outlined;
      case PaymentMethod.wallet:
        return Icons.account_balance_wallet_outlined;
      case PaymentMethod.credit:
        return Icons.person_outline;
    }
  }
}
