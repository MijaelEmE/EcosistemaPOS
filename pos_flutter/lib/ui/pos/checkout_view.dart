import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/sale_bloc.dart';
import '../../../logic/sale_state.dart';
import '../../../logic/sale_event.dart';
import '../../../logic/models/payment_method.dart';
import 'widgets/payment_selector.dart';

class CheckoutView extends StatefulWidget {
  const CheckoutView({super.key});

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  PaymentMethod? _selectedMethod;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, state) {
        final total = state.totalCents / 100.0;

        return PopScope(
          canPop: false,
          onPopInvoked: (didPop) {
            if (didPop) return;
            context.read<SaleBloc>().add(CancelCheckout());
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Checkout'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  context.read<SaleBloc>().add(CancelCheckout());
                },
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '\$${total.toStringAsFixed(2)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Total Amount Due',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 48),
                        PaymentMethodSelector(
                          isVertical: true,
                          selectedMethod: _selectedMethod,
                          onSelected: (method) =>
                              setState(() => _selectedMethod = method),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: ElevatedButton(
                    onPressed: _selectedMethod != null
                        ? () {
                            context
                                .read<SaleBloc>()
                                .add(ConfirmPayment(_selectedMethod!));
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'CHARGE',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
