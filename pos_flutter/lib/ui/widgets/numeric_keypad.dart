import 'package:flutter/material.dart';
import '../style/app_style.dart';

class NumericKeypad extends StatelessWidget {
  final Function(String) onKeyPressed;
  final VoidCallback onDeletePressed;
  final VoidCallback? onClearPressed;

  const NumericKeypad({
    super.key,
    required this.onKeyPressed,
    required this.onDeletePressed,
    this.onClearPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildRow(['1', '2', '3']),
        const SizedBox(height: AppStyle.spaceS),
        _buildRow(['4', '5', '6']),
        const SizedBox(height: AppStyle.spaceS),
        _buildRow(['7', '8', '9']),
        const SizedBox(height: AppStyle.spaceS),
        _buildRow(['CLR', '0', 'DEL']),
      ],
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((key) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppStyle.spaceXS),
            child: _buildKey(key),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildKey(String key) {
    bool isSpecial = key == 'DEL' || key == 'CLR';

    return SizedBox(
      height: 64, // Greater than 48px
      child: OutlinedButton(
        onPressed: () {
          if (key == 'DEL') {
            onDeletePressed();
          } else if (key == 'CLR') {
            onClearPressed?.call();
          } else {
            onKeyPressed(key);
          }
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: isSpecial ? Colors.grey[200] : Colors.white,
          foregroundColor: AppStyle.textDark,
          side: BorderSide(color: Colors.grey[300]!, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: key == 'DEL'
            ? const Icon(Icons.backspace_outlined)
            : Text(key,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
