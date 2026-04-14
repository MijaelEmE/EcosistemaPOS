import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'layout/pos_tablet_view.dart';
import 'layout/pos_mobile_view.dart';
import 'checkout_view.dart';
import '../../logic/sale_bloc.dart';
import '../../logic/sale_state.dart';
import '../../logic/sale_event.dart';
import '../../logic/shift_bloc.dart';
import '../../logic/shift_state.dart';
import 'widgets/checkout_dialog.dart';

class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ShiftBloc, ShiftState>(
          listener: (context, state) {
            context.read<SaleBloc>().add(UpdateShiftId(state.currentShift?.id));
          },
        ),
        BlocListener<SaleBloc, SaleState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == SaleStatus.checkout) {
              final isTablet = MediaQuery.of(context).size.width > 800;
              if (isTablet) {
                _showCheckoutDialog(context);
              }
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
        ),
      ],
      child: BlocBuilder<SaleBloc, SaleState>(
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth > 800;

              if (isTablet) {
                return const PosTabletView();
              } else {
                if (state.status == SaleStatus.checkout) {
                  return const CheckoutView();
                }
                return PosMobileView();
              }
            },
          );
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
