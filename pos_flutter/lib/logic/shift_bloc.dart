import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repository/shift_repository.dart';
import 'shift_event.dart';
import 'shift_state.dart';

class ShiftBloc extends Bloc<ShiftEvent, ShiftState> {
  final ShiftRepository repository;

  ShiftBloc({required this.repository}) : super(ShiftState()) {
    on<LoadCurrentShift>((event, emit) async {
      emit(state.copyWith(status: ShiftStatus.loading));
      try {
        final shift = await repository.getCurrentShift();
        if (shift != null) {
          emit(state.copyWith(
              status: ShiftStatus.open, currentShift: () => shift));
        } else {
          emit(state.copyWith(status: ShiftStatus.closed));
        }
      } catch (e) {
        emit(state.copyWith(
            status: ShiftStatus.error, errorMessage: () => e.toString()));
      }
    });

    on<StartShift>((event, emit) async {
      emit(state.copyWith(status: ShiftStatus.loading));
      try {
        await repository.startShift(event.initialBalanceCents);
        add(LoadCurrentShift());
      } catch (e) {
        emit(state.copyWith(
            status: ShiftStatus.error, errorMessage: () => e.toString()));
      }
    });

    on<EndShift>((event, emit) async {
      if (state.currentShift == null) return;
      emit(state.copyWith(status: ShiftStatus.loading));
      try {
        await repository.endShift(
            state.currentShift!.id, event.finalBalanceCents);
        emit(state.copyWith(
            status: ShiftStatus.closed, currentShift: () => null));
      } catch (e) {
        emit(state.copyWith(
            status: ShiftStatus.error, errorMessage: () => e.toString()));
      }
    });
  }
}
