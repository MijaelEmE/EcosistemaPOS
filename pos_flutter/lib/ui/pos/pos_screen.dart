import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'layout/pos_tablet_view.dart';
import 'layout/pos_mobile_view.dart';
import '../../logic/sale_bloc.dart';
import '../../logic/sale_state.dart';
import 'widgets/checkout_dialog.dart'; // We'll create this next

class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SaleBloc, SaleState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == SaleStatus.checkout) {
          _showCheckoutDialog(context);
        } else if (state.status == SaleStatus.completed) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sale completed successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state.status == SaleStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${state.error ?? "Unknown error"}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 800) {
            return const PosTabletView();
          } else {
            return const PosMobileView();
          }
        },
      ),
    );
  }

  void _showCheckoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const CheckoutDialog(),
    );
  }
}
