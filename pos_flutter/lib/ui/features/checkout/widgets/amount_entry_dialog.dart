import 'package:flutter/material.dart';
import 'package:pos_flutter/logic/models/payment_method.dart';
import 'package:pos_flutter/ui/core/colors.dart';
import 'package:pos_flutter/ui/core/typography.dart';
import 'package:pos_flutter/ui/shared/widgets/minimal_button.dart';

class AmountEntryDialog extends StatefulWidget {
  final PaymentMethod method;
  final int remainingCents;

  const AmountEntryDialog({
    super.key,
    required this.method,
    required this.remainingCents,
  });

  @override
  State<AmountEntryDialog> createState() => _AmountEntryDialogState();
}

class _AmountEntryDialogState extends State<AmountEntryDialog> {
  String _amountString = '';

  int get _amountCents {
    if (_amountString.isEmpty) return 0;
    return int.tryParse(_amountString) ?? 0;
  }

  double get _amountDouble => _amountCents / 100.0;

  void _onKeyTap(String key) {
    setState(() {
      if (key == 'C') {
        _amountString = '';
      } else if (key == 'backspace') {
        if (_amountString.isNotEmpty) {
          _amountString = _amountString.substring(0, _amountString.length - 1);
        }
      } else {
        // Prevent too many digits (max 10 million - 99.999.999,99)
        if (_amountString.length >= 10) return;

        final newAmountString = _amountString + key;
        final newAmountCents = int.tryParse(newAmountString) ?? 0;

        // Validation: Only "Efectivo" allows overpayment
        if (widget.method.id != 'cash' &&
            newAmountCents > widget.remainingCents) {
          _amountString = widget.remainingCents.toString();
        } else {
          _amountString = newAmountString;
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // Default to remaining cents if possible
    _amountString = widget.remainingCents.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      backgroundColor: AppColors.background,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.accent, width: 1),
      ),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Cobrar con ${widget.method.name}',
              style: AppTypography.header,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.accent, width: 2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('\$',
                      style: AppTypography.display
                          .copyWith(color: AppColors.textSecondary)),
                  Text(
                    _amountDouble.toStringAsFixed(2),
                    style: AppTypography.display.copyWith(fontSize: 48),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildKeypad(),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: MinimalButton(
                    label: 'CANCELAR',
                    type: MinimalButtonType.outline,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: MinimalButton(
                    label: 'AGREGAR',
                    onTap: _amountCents > 0
                        ? () => Navigator.of(context).pop(_amountCents)
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        ...['1', '2', '3', '4', '5', '6', '7', '8', '9', '00', '0', 'backspace']
            .map((key) {
          if (key == 'backspace') {
            return _buildKeypadButton(
              onTap: () => _onKeyTap(key),
              onLongPress: () => _onKeyTap('C'),
              child: const Icon(Icons.backspace_outlined,
                  size: 24, color: AppColors.textPrimary),
            );
          }
          return _buildKeypadButton(
            onTap: () => _onKeyTap(key),
            child: Text(
              key,
              style: AppTypography.header.copyWith(fontSize: 24),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildKeypadButton(
      {required VoidCallback onTap,
      VoidCallback? onLongPress,
      required Widget child}) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border, width: 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: child,
      ),
    );
  }
}
