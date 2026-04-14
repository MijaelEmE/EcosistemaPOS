import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/shift_bloc.dart';
import '../../logic/shift_state.dart';
import '../style/app_style.dart';

class ShiftStatusIndicator extends StatelessWidget {
  final bool showLabel;
  const ShiftStatusIndicator({super.key, this.showLabel = false});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShiftBloc, ShiftState>(
      builder: (context, state) {
        final bool isOpen = state.isOpen;
        final color = isOpen ? AppStyle.successGreen : AppStyle.dangerRed;

        if (showLabel) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.point_of_sale, color: color),
              const SizedBox(width: 8),
              Text(
                isOpen ? 'CAJA ABIERTA' : 'CAJA CERRADA',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          );
        }

        return Icon(
          Icons.point_of_sale,
          color: color,
        );
      },
    );
  }
}
