import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repository/sale_repository.dart';
import 'sale_event.dart';
import 'sale_state.dart';

class SaleBloc extends Bloc<SaleEvent, SaleState> {
  final SaleRepository repository;

  SaleBloc(this.repository) : super(SaleInitial()) {
    on<CreateSaleEvent>((event, emit) async {
      emit(SaleLoading());
      try {
        final streamId = 'sale-${DateTime.now().millisecondsSinceEpoch}';
        await repository.createSale(streamId, event.items);
        emit(SaleSuccess());
      } catch (e) {
        emit(SaleFailure(e.toString()));
      }
    });
  }
}
