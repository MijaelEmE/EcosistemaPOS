import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repository/sale_repository.dart';
import '../data/repository/product_repository.dart';
import 'models/cart_item.dart';
import 'sale_event.dart';
import 'sale_state.dart';

class SaleBloc extends Bloc<SaleEvent, SaleState> {
  final SaleRepository repository;
  final ProductRepository productRepository;
  StreamSubscription? _productSubscription;

  SaleBloc({
    required this.repository,
    required this.productRepository,
  }) : super(SaleState()) {
    _productSubscription = productRepository.watchProducts().listen((products) {
      add(UpdateCartPrices(products));
    });

    on<UpdateCartPrices>((event, emit) {
      if (state.status == SaleStatus.completed) return;

      final updatedItems = state.items.map((cartItem) {
        final product =
            event.products.where((p) => p.id == cartItem.productId).firstOrNull;
        if (product != null && product.priceCents != cartItem.priceCents) {
          return cartItem.copyWith(priceCents: product.priceCents);
        }
        return cartItem;
      }).toList();

      emit(state.copyWith(items: updatedItems));
    });

    on<AddItem>((event, emit) {
      if (state.status == SaleStatus.completed) return;

      final items = List<CartItem>.from(state.items);
      final index =
          items.indexWhere((i) => i.productId == event.item.productId);

      if (index >= 0) {
        items[index] = items[index].copyWith(
          quantity: items[index].quantity + event.item.quantity,
        );
      } else {
        items.add(event.item);
      }

      emit(state.copyWith(items: items, status: SaleStatus.draft));
    });

    on<RemoveItem>((event, emit) {
      if (state.status == SaleStatus.completed) return;

      final items = List<CartItem>.from(state.items)
        ..removeWhere((i) => i.productId == event.productId);

      emit(state.copyWith(items: items));
    });

    on<UpdateQuantity>((event, emit) {
      if (state.status == SaleStatus.completed) return;

      final items = List<CartItem>.from(state.items);
      final index = items.indexWhere((i) => i.productId == event.productId);

      if (index >= 0) {
        if (event.quantity <= 0) {
          items.removeAt(index);
        } else {
          items[index] = items[index].copyWith(quantity: event.quantity);
        }
        emit(state.copyWith(items: items));
      }
    });

    on<StartCheckout>((event, emit) {
      if (state.items.isEmpty) return;
      emit(state.copyWith(status: SaleStatus.checkout));
    });

    on<CancelCheckout>((event, emit) {
      emit(state.copyWith(status: SaleStatus.draft));
    });

    on<ConfirmPayment>((event, emit) async {
      if (state.status != SaleStatus.checkout) return;

      try {
        final streamId = 'sale-${DateTime.now().millisecondsSinceEpoch}';
        await repository.createSale(streamId, state.items);
        emit(state.copyWith(
          status: SaleStatus.completed,
          paymentMethod: event.method,
        ));
      } catch (e) {
        emit(state.copyWith(
          status: SaleStatus.failure,
          error: e.toString(),
        ));
      }
    });

    on<ClearSale>((event, emit) {
      emit(SaleState());
    });
  }

  @override
  Future<void> close() {
    _productSubscription?.cancel();
    return super.close();
  }
}
