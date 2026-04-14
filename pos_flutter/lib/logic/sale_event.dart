import 'models/cart_item.dart';
import 'models/payment_method.dart';
import 'models/payment.dart';
import '../data/local/db.dart';

abstract class SaleEvent {}

class AddItem extends SaleEvent {
  final CartItem item;
  AddItem(this.item);
}

class RemoveItem extends SaleEvent {
  final String productId;
  RemoveItem(this.productId);
}

class UpdateQuantity extends SaleEvent {
  final String productId;
  final int quantity;
  UpdateQuantity(this.productId, this.quantity);
}

class StartCheckout extends SaleEvent {}

class ConfirmPayment extends SaleEvent {
  final PaymentMethod method;
  ConfirmPayment(this.method);
}

class CancelCheckout extends SaleEvent {}

class ClearSale extends SaleEvent {}

class UpdateCartPrices extends SaleEvent {
  final List<Product> products;
  UpdateCartPrices(this.products);
}

class AddPayment extends SaleEvent {
  final Payment payment;
  AddPayment(this.payment);
}

class RemovePayment extends SaleEvent {
  final int index;
  RemovePayment(this.index);
}

class ClearPayments extends SaleEvent {}

class SetCustomer extends SaleEvent {
  final String? customerId;
  SetCustomer(this.customerId);
}

class UpdateShiftId extends SaleEvent {
  final String? shiftId;
  UpdateShiftId(this.shiftId);
}
