import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/sale_bloc.dart';
import '../../logic/sale_state.dart';
import '../../logic/sale_event.dart';
import '../style/app_style.dart';

class ChargeButton extends StatelessWidget {
  const ChargeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, state) {
        final total = state.totalCents / 100.0;
        final bool isEmpty = state.items.isEmpty;
        final bool isShiftOpen = state.shiftId != null;

        return ElevatedButton(
          onPressed: (isEmpty || !isShiftOpen)
              ? null
              : () {
                  context.read<SaleBloc>().add(StartCheckout());
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppStyle.successGreen,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey.shade300,
            padding: const EdgeInsets.symmetric(horizontal: AppStyle.spaceM),
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            isShiftOpen
                ? 'COBRAR \$${total.toStringAsFixed(2)}'
                : 'CAJA CERRADA',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        );
      },
    );
  }
}
