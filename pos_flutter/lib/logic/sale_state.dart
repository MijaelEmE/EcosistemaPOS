import 'models/cart_item.dart';
import 'models/payment_method.dart';

enum SaleStatus { draft, checkout, completed, failure }

class SaleState {
  final List<CartItem> items;
  final SaleStatus status;
  final PaymentMethod? paymentMethod;
  final String? error;

  SaleState({
    this.items = const [],
    this.status = SaleStatus.draft,
    this.paymentMethod,
    this.error,
  });

  int get subtotalCents =>
      items.fold(0, (sum, item) => sum + item.subtotalCents);

  // Tax is 10%
  int get taxCents => (subtotalCents * 0.10).round();

  int get totalCents => subtotalCents + taxCents;

  SaleState copyWith({
    List<CartItem>? items,
    SaleStatus? status,
    PaymentMethod? paymentMethod,
    String? error,
  }) {
    return SaleState(
      items: items ?? this.items,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      error: error ?? this.error,
    );
  }
}
