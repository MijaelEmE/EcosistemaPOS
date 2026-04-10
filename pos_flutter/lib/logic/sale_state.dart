abstract class SaleState {}

class SaleInitial extends SaleState {}

class SaleLoading extends SaleState {}

class SaleSuccess extends SaleState {}

class SaleFailure extends SaleState {
  final String error;
  SaleFailure(this.error);
}
