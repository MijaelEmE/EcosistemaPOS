class PaymentMethod {
  final String id;
  final String name;
  final String? icon;
  final bool isDefault;

  const PaymentMethod({
    required this.id,
    required this.name,
    this.icon,
    this.isDefault = false,
  });

  // Legacy enum compatibility
  static const cash = PaymentMethod(
      id: 'cash', name: 'Efectivo', icon: 'payments', isDefault: true);
  static const card = PaymentMethod(
      id: 'card', name: 'Tarjeta', icon: 'credit_card', isDefault: true);
  static const wallet = PaymentMethod(
      id: 'wallet',
      name: 'Billetera',
      icon: 'account_balance_wallet',
      isDefault: true);
  static const credit = PaymentMethod(
      id: 'credit', name: 'Fiado', icon: 'timer', isDefault: true);

  static List<PaymentMethod> get values => [cash, card, wallet, credit];

  // For backward compatibility with Enum.byName
  static PaymentMethod byName(String name) {
    return values.firstWhere((e) => e.id == name, orElse: () => cash);
  }

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String?,
      isDefault: json['is_default'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'is_default': isDefault,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentMethod &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  String get displayName => name;

  @override
  String toString() => 'PaymentMethod($id, $name)';
}
