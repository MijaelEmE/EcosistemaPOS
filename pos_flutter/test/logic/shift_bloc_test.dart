import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/data/repository/shift_repository.dart';
import 'package:pos_flutter/logic/shift_bloc.dart';
import 'package:pos_flutter/logic/shift_event.dart';
import 'package:pos_flutter/logic/shift_state.dart';

class MockShiftRepository extends Mock implements ShiftRepository {}

void main() {
  late ShiftRepository repository;
  late ShiftBloc shiftBloc;

  setUp(() {
    repository = MockShiftRepository();
    shiftBloc = ShiftBloc(repository: repository);
  });

  tearDown(() {
    shiftBloc.close();
  });

  final mockShift = Shift(
    id: 'shift-1',
    userId: 'user-1',
    startTime: DateTime.now(),
    initialBalanceCents: 1000,
    status: 'OPEN',
  );

  group('ShiftBloc', () {
    blocTest<ShiftBloc, ShiftState>(
      'emits [loading, open] when LoadCurrentShift finds an open shift',
      build: () {
        when(() => repository.getCurrentShift())
            .thenAnswer((_) async => mockShift);
        return shiftBloc;
      },
      act: (bloc) => bloc.add(LoadCurrentShift()),
      expect: () => [
        predicate<ShiftState>((state) => state.status == ShiftStatus.loading),
        predicate<ShiftState>((state) =>
            state.status == ShiftStatus.open &&
            state.currentShift == mockShift),
      ],
    );

    blocTest<ShiftBloc, ShiftState>(
      'emits [loading, closed] when LoadCurrentShift finds no open shift',
      build: () {
        when(() => repository.getCurrentShift()).thenAnswer((_) async => null);
        return shiftBloc;
      },
      act: (bloc) => bloc.add(LoadCurrentShift()),
      expect: () => [
        predicate<ShiftState>((state) => state.status == ShiftStatus.loading),
        predicate<ShiftState>((state) => state.status == ShiftStatus.closed),
      ],
    );

    blocTest<ShiftBloc, ShiftState>(
      'emits [loading, open] when StartShift is successful',
      build: () {
        when(() => repository.startShift(any()))
            .thenAnswer((_) async => Future.value());
        when(() => repository.getCurrentShift())
            .thenAnswer((_) async => mockShift);
        return shiftBloc;
      },
      act: (bloc) => bloc.add(StartShift(1000)),
      expect: () => [
        predicate<ShiftState>((state) => state.status == ShiftStatus.loading),
        predicate<ShiftState>((state) =>
            state.status == ShiftStatus.loading), // from LoadCurrentShift
        predicate<ShiftState>((state) =>
            state.status == ShiftStatus.open &&
            state.currentShift == mockShift),
      ],
    );

    blocTest<ShiftBloc, ShiftState>(
      'emits [loading, closed] when EndShift is successful',
      build: () {
        when(() => repository.endShift(any(), any()))
            .thenAnswer((_) async => Future.value());
        return shiftBloc;
      },
      seed: () => ShiftState(status: ShiftStatus.open, currentShift: mockShift),
      act: (bloc) => bloc.add(EndShift(2000)),
      expect: () => [
        predicate<ShiftState>((state) => state.status == ShiftStatus.loading),
        predicate<ShiftState>((state) =>
            state.status == ShiftStatus.closed && state.currentShift == null),
      ],
      verify: (_) {
        verify(() => repository.endShift('shift-1', 2000)).called(1);
      },
    );

    blocTest<ShiftBloc, ShiftState>(
      'emits [error] when repository fails',
      build: () {
        when(() => repository.getCurrentShift())
            .thenThrow(Exception('DB Error'));
        return shiftBloc;
      },
      act: (bloc) => bloc.add(LoadCurrentShift()),
      expect: () => [
        predicate<ShiftState>((state) => state.status == ShiftStatus.loading),
        predicate<ShiftState>((state) =>
            state.status == ShiftStatus.error &&
            state.errorMessage!.contains('DB Error')),
      ],
    );
  });
}
