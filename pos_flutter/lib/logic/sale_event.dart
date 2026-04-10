abstract class SaleEvent {}

class CreateSaleEvent extends SaleEvent {
  final List<Map<String, dynamic>> items;
  CreateSaleEvent(this.items);
}
