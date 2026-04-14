import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/shift_bloc.dart';
import '../../logic/shift_event.dart';
import '../../logic/shift_state.dart';
import '../style/app_style.dart';
import '../widgets/numeric_keypad.dart';

class ShiftManagementScreen extends StatefulWidget {
  const ShiftManagementScreen({super.key});

  @override
  State<ShiftManagementScreen> createState() => _ShiftManagementScreenState();
}

class _ShiftManagementScreenState extends State<ShiftManagementScreen> {
  String _amountString = "0";

  void _onKeyTap(String key) {
    setState(() {
      if (_amountString == "0") {
        _amountString = key;
      } else {
        _amountString += key;
      }
    });
  }

  void _onDeleteTap() {
    setState(() {
      if (_amountString.length > 1) {
        _amountString = _amountString.substring(0, _amountString.length - 1);
      } else {
        _amountString = "0";
      }
    });
  }

  void _onClearTap() {
    setState(() {
      _amountString = "0";
    });
  }

  int get _amountCents => int.tryParse(_amountString) ?? 0;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShiftBloc, ShiftState>(
      listener: (context, state) {
        if (state.status == ShiftStatus.open ||
            state.status == ShiftStatus.closed) {
          if (state.errorMessage == null) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          }
        }
        if (state.status == ShiftStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? "Error")),
          );
        }
      },
      builder: (context, state) {
        final bool isOpening =
            state.status == ShiftStatus.closed || state.currentShift == null;
        final String title = isOpening ? "Abrir Caja" : "Cerrar Caja";
        final String label =
            isOpening ? "Monto Inicial" : "Monto Final en Caja";

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
          ),
          body: Padding(
            padding: const EdgeInsets.all(AppStyle.spaceM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppStyle.spaceM),
                Container(
                  padding: const EdgeInsets.all(AppStyle.spaceL),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppStyle.primaryBlue, width: 2),
                  ),
                  child: Text(
                    "\$${(_amountCents / 100).toStringAsFixed(2)}",
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: AppStyle.primaryBlue,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const Spacer(),
                NumericKeypad(
                  onKeyPressed: _onKeyTap,
                  onDeletePressed: _onDeleteTap,
                  onClearPressed: _onClearTap,
                ),
                const SizedBox(height: AppStyle.spaceL),
                ElevatedButton(
                  onPressed: state.status == ShiftStatus.loading
                      ? null
                      : () {
                          if (isOpening) {
                            context
                                .read<ShiftBloc>()
                                .add(StartShift(_amountCents));
                          } else {
                            context
                                .read<ShiftBloc>()
                                .add(EndShift(_amountCents));
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isOpening ? AppStyle.successGreen : AppStyle.dangerRed,
                    minimumSize: const Size.fromHeight(64),
                  ),
                  child: state.status == ShiftStatus.loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          isOpening ? "INICIAR TURNO" : "FINALIZAR TURNO",
                          style: const TextStyle(
                              fontSize: 18, color: Colors.white),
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
