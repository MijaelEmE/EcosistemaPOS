import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repository/sale_repository.dart';
import 'history_event.dart';
import 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final SaleRepository repository;
  StreamSubscription? _subscription;

  HistoryBloc(this.repository) : super(HistoryState()) {
    on<LoadHistory>((event, emit) {
      emit(state.copyWith(status: HistoryStatus.loading));
      _subscription?.cancel();
      _subscription = repository.watchSales(query: state.query).listen((sales) {
        add(UpdateHistory(sales));
      });
    });

    on<SearchHistory>((event, emit) {
      emit(state.copyWith(status: HistoryStatus.loading, query: event.query));
      _subscription?.cancel();
      _subscription = repository.watchSales(query: event.query).listen((sales) {
        add(UpdateHistory(sales));
      });
    });

    on<SelectSale>((event, emit) async {
      emit(state.copyWith(status: HistoryStatus.loading));
      try {
        final sale = await repository.getSaleById(event.saleId);
        final items = await repository.getSaleItems(event.saleId);
        emit(state.copyWith(
          status: HistoryStatus.loaded,
          selectedSale: () => sale,
          selectedSaleItems: items,
        ));
      } catch (e) {
        emit(state.copyWith(
          status: HistoryStatus.failure,
          error: () => e.toString(),
        ));
      }
    });

    on<UpdateHistory>((event, emit) {
      emit(state.copyWith(
        status: HistoryStatus.loaded,
        sales: event.sales,
      ));
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
