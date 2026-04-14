import 'package:flutter/material.dart';
import '../../../logic/models/payment_method.dart';

class PaymentMethodSelector extends StatelessWidget {
  final PaymentMethod? selectedMethod;
  final ValueChanged<PaymentMethod> onSelected;
  final bool isVertical;

  const PaymentMethodSelector({
    super.key,
    this.selectedMethod,
    required this.onSelected,
    this.isVertical = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Method',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        if (isVertical)
          ...PaymentMethod.values.map((method) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _PaymentMethodCard(
                  method: method,
                  isSelected: selectedMethod == method,
                  onTap: () => onSelected(method),
                  isVertical: true,
                ),
              ))
        else
          Row(
            children: PaymentMethod.values.map((method) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: _PaymentMethodCard(
                    method: method,
                    isSelected: selectedMethod == method,
                    onTap: () => onSelected(method),
                    isVertical: false,
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final PaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isVertical;

  const _PaymentMethodCard({
    required this.method,
    required this.isSelected,
    required this.onTap,
    required this.isVertical,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? Colors.blue.shade50 : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: isVertical ? 16 : 20,
            horizontal: isVertical ? 16 : 0,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: isVertical
              ? Row(
                  children: [
                    Icon(
                      _getIconForMethod(method),
                      color: isSelected ? Colors.blue : Colors.grey.shade600,
                      size: 28,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      method.displayName,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.blue.shade800
                            : Colors.grey.shade800,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    if (isSelected)
                      const Icon(Icons.check_circle, color: Colors.blue),
                  ],
                )
              : Column(
                  children: [
                    Icon(
                      _getIconForMethod(method),
                      color: isSelected ? Colors.blue : Colors.grey.shade600,
                      size: 28,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      method.displayName,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.blue.shade800
                            : Colors.grey.shade800,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
        ),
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
