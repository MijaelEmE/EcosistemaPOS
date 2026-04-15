import 'payment_method.dart';

class Payment {
  final PaymentMethod method;
  final int amountCents;
  final String? reference;

  Payment({
    required this.method,
    required this.amountCents,
    this.reference,
  });

  Map<String, dynamic> toJson() {
    return {
      'method': method.id,
      'amountCents': amountCents,
      'reference': reference,
    };
  }

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      method: PaymentMethod.byName(json['method']),
      amountCents: json['amountCents'],
      reference: json['reference'],
    );
  }
}
