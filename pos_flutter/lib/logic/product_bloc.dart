import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repository/product_repository.dart';
import '../data/local/db.dart';

// Events
abstract class ProductEvent {}

class LoadProducts extends ProductEvent {}

class SearchProducts extends ProductEvent {
  final String query;
  SearchProducts(this.query);
}

class _UpdateProducts extends ProductEvent {
  final List<Product> products;
  _UpdateProducts(this.products);
}

// State
abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<Product> products;
  final String query;
  ProductLoaded(this.products, {this.query = ''});
}

class ProductError extends ProductState {
  final String message;
  ProductError(this.message);
}

// Bloc
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository repository;
  StreamSubscription? _subscription;

  ProductBloc(this.repository) : super(ProductInitial()) {
    on<LoadProducts>((event, emit) {
      emit(ProductLoading());
      _subscription?.cancel();
      _subscription = repository.watchProducts().listen((products) {
        add(_UpdateProducts(products));
      });
    });

    on<SearchProducts>((event, emit) {
      emit(ProductLoading());
      _subscription?.cancel();
      _subscription = repository.searchProducts(event.query).listen((products) {
        add(_UpdateProducts(products));
      });
    });

    on<_UpdateProducts>((event, emit) {
      emit(ProductLoaded(event.products));
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
