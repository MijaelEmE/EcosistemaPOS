import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repository/sale_repository.dart';
import '../data/repository/product_repository.dart';
import 'models/cart_item.dart';
import 'models/payment.dart';
import 'models/payment_method.dart';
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
      if (state.shiftId == null) {
        emit(state.copyWith(
          status: SaleStatus.failure,
          error: 'Debe abrir caja antes de agregar productos',
        ));
        return;
      }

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

      emit(state.copyWith(items: items, status: SaleStatus.draft, error: null));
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
      if (state.shiftId == null) {
        emit(state.copyWith(
          status: SaleStatus.failure,
          error: 'Debe abrir caja antes de iniciar el cobro',
        ));
        return;
      }
      emit(state.copyWith(status: SaleStatus.checkout, error: null));
    });

    on<CancelCheckout>((event, emit) {
      emit(state.copyWith(status: SaleStatus.draft, payments: []));
    });

    on<AddPayment>((event, emit) {
      if (state.status != SaleStatus.checkout) return;

      if (event.payment.method == PaymentMethod.credit &&
          state.customerId == null) {
        emit(state.copyWith(
          status: SaleStatus.failure,
          error: 'El pago fiado requiere seleccionar un cliente',
        ));
        // Reset status to checkout after a short delay or just emit failure and UI handles it
        return;
      }

      final payments = List<Payment>.from(state.payments)..add(event.payment);
      emit(state.copyWith(payments: payments, error: null));
    });

    on<RemovePayment>((event, emit) {
      final payments = List<Payment>.from(state.payments)
        ..removeAt(event.index);
      emit(state.copyWith(payments: payments));
    });

    on<ClearPayments>((event, emit) {
      emit(state.copyWith(payments: []));
    });

    on<SetCustomer>((event, emit) {
      emit(state.copyWith(customerId: event.customerId));
    });

    on<UpdateShiftId>((event, emit) {
      emit(state.copyWith(shiftId: event.shiftId));
    });

    on<ConfirmPayment>((event, emit) async {
      if (state.status != SaleStatus.checkout) return;
      if (!state.isPaidInFull) {
        emit(state.copyWith(
          status: SaleStatus.failure,
          error: 'El pago está incompleto',
        ));
        return;
      }

      try {
        final streamId = 'sale-${DateTime.now().millisecondsSinceEpoch}';
        // Update SaleRepository to handle multiple payments and shiftId
        await repository.createSale(
          streamId: streamId,
          items: state.items,
          payments: state.payments,
          shiftId: state.shiftId!,
          customerId: state.customerId,
        );
        emit(state.copyWith(
          status: SaleStatus.completed,
          paymentMethod: state.payments.first.method, // For compatibility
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
