import 'package:flutter/foundation.dart';
import 'models/cart_item.dart';
import 'models/payment_method.dart';
import 'models/payment.dart';

enum SaleStatus { draft, checkout, completed, failure }

class SaleState {
  final List<CartItem> items;
  final List<Payment> payments;
  final String? shiftId;
  final String? customerId;
  final SaleStatus status;
  final PaymentMethod?
      paymentMethod; // Keep for backward compatibility if needed, but payments list is primary
  final String? lastSaleId;
  final String? error;

  SaleState({
    this.items = const [],
    this.payments = const [],
    this.shiftId,
    this.customerId,
    this.status = SaleStatus.draft,
    this.paymentMethod,
    this.lastSaleId,
    this.error,
  });

  int get subtotalCents =>
      items.fold(0, (sum, item) => sum + item.subtotalCents);

  int get grossSubtotalCents =>
      items.fold(0, (sum, item) => sum + item.grossSubtotalCents);

  int get totalDiscountCents =>
      items.fold(0, (sum, item) => sum + item.discountCents);

  // Tax is 10% of gross subtotal
  int get taxCents => (grossSubtotalCents * 0.10).round();

  int get totalCents => grossSubtotalCents + taxCents - totalDiscountCents;

  int get paidCents => payments.fold(0, (sum, p) => sum + p.amountCents);

  int get remainingCents => (totalCents - paidCents).clamp(0, totalCents);

  int get changeCents => (paidCents - totalCents).clamp(0, paidCents);

  bool get isPaidInFull => paidCents >= totalCents;

  SaleState copyWith({
    List<CartItem>? items,
    List<Payment>? payments,
    String? Function()? shiftId,
    String? Function()? customerId,
    SaleStatus? status,
    PaymentMethod? paymentMethod,
    String? Function()? lastSaleId,
    String? Function()? error,
  }) {
    return SaleState(
      items: items ?? this.items,
      payments: payments ?? this.payments,
      shiftId: shiftId != null ? shiftId() : this.shiftId,
      customerId: customerId != null ? customerId() : this.customerId,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      lastSaleId: lastSaleId != null ? lastSaleId() : this.lastSaleId,
      error: error != null ? error() : this.error,
    );
  }
}
