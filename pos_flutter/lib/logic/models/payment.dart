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
      'method': method.name,
      'amountCents': amountCents,
      'reference': reference,
    };
  }

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      method: PaymentMethod.values.byName(json['method']),
      amountCents: json['amountCents'],
      reference: json['reference'],
    );
  }
}
