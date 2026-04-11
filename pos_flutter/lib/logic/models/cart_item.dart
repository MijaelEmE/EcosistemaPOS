class CartItem {
  final String productId;
  final String name;
  final int priceCents;
  final int quantity;
  final int discountCents;

  CartItem({
    required this.productId,
    required this.name,
    required this.priceCents,
    this.quantity = 1,
    this.discountCents = 0,
  });

  int get subtotalCents => (priceCents * quantity) - discountCents;

  int get grossSubtotalCents => priceCents * quantity;

  CartItem copyWith({
    String? productId,
    String? name,
    int? priceCents,
    int? quantity,
    int? discountCents,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      priceCents: priceCents ?? this.priceCents,
      quantity: quantity ?? this.quantity,
      discountCents: discountCents ?? this.discountCents,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'name': name,
      'price_cents': priceCents,
      'quantity': quantity,
      'discount_cents': discountCents,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['product_id'],
      name: json['name'],
      priceCents: json['price_cents'],
      quantity: json['quantity'],
      discountCents: json['discount_cents'] ?? 0,
    );
  }
}
