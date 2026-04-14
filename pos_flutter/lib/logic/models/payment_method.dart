enum PaymentMethod {
  cash,
  card,
  wallet,
  credit,
}

extension PaymentMethodExtension on PaymentMethod {
  String get displayName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Efectivo';
      case PaymentMethod.card:
        return 'Tarjeta';
      case PaymentMethod.wallet:
        return 'Billetera';
      case PaymentMethod.credit:
        return 'Fiado';
    }
  }
}
