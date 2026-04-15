import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/shift_bloc.dart';
import 'package:pos_flutter/logic/shift_event.dart';
import 'package:pos_flutter/logic/shift_state.dart';
import 'package:pos_flutter/ui/shell/main_navigation_shell.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:pos_flutter/data/local/db.dart';

class MockShiftBloc extends MockBloc<ShiftEvent, ShiftState>
    implements ShiftBloc {}

class MockSaleBloc extends MockBloc<SaleEvent, SaleState> implements SaleBloc {}

void main() {
  late ShiftBloc shiftBloc;
  late SaleBloc saleBloc;

  setUpAll(() {
    registerFallbackValue(UpdateShiftId(null));
  });

  setUp(() {
    shiftBloc = MockShiftBloc();
    saleBloc = MockSaleBloc();

    // Default states
    when(() => shiftBloc.state).thenReturn(ShiftState());
    when(() => saleBloc.state).thenReturn(SaleState());

    // Default stream
    when(() => shiftBloc.stream).thenAnswer((_) => Stream.empty());
    when(() => saleBloc.stream).thenAnswer((_) => Stream.empty());
  });

  testWidgets('MainNavigationShell syncs shiftId to SaleBloc when shift opens',
      (tester) async {
    // 1. Arrange
    final states = StreamController<ShiftState>.broadcast();
    whenListen(shiftBloc, states.stream, initialState: ShiftState());

    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: shiftBloc),
            BlocProvider.value(value: saleBloc),
          ],
          child: const MainNavigationShell(
            destinations: [
              MainNavigationDestination(
                label: 'Test',
                icon: Icons.home,
                screen: Scaffold(body: Text('Catalog')),
              ),
            ],
          ),
        ),
      ),
    );

    // 2. Act: Emit an open shift state
    final openShift = Shift(
      id: 'shift-123',
      userId: 'user-1',
      startTime: DateTime.now(),
      status: 'OPEN',
      initialBalanceCents: 1000,
    );

    states.add(ShiftState(
      status: ShiftStatus.open,
      currentShift: openShift,
    ));

    // We need to pump to trigger the BlocListener
    await tester.pump();

    // 3. Assert: Verify that UpdateShiftId event was dispatched to SaleBloc
    verify(() => saleBloc.add(any(
        that: isA<UpdateShiftId>()
            .having((e) => e.shiftId, 'shiftId', 'shift-123')))).called(1);

    await states.close();
  });

  testWidgets(
      'MainNavigationShell clears shiftId in SaleBloc when shift closes',
      (tester) async {
    // 1. Arrange
    final states = StreamController<ShiftState>.broadcast();
    final initialShift = Shift(
      id: 'shift-123',
      userId: 'user-1',
      startTime: DateTime.now(),
      status: 'OPEN',
      initialBalanceCents: 1000,
    );

    whenListen(shiftBloc, states.stream,
        initialState: ShiftState(
          status: ShiftStatus.open,
          currentShift: initialShift,
        ));

    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: shiftBloc),
            BlocProvider.value(value: saleBloc),
          ],
          child: const MainNavigationShell(
            destinations: [
              MainNavigationDestination(
                label: 'Test',
                icon: Icons.home,
                screen: Scaffold(body: Text('Catalog')),
              ),
            ],
          ),
        ),
      ),
    );

    // 2. Act: Emit a closed shift state
    states.add(ShiftState(
      status: ShiftStatus.closed,
      currentShift: null,
    ));

    await tester.pump();

    // 3. Assert: Verify that UpdateShiftId(null) was dispatched
    verify(() => saleBloc.add(any(
        that: isA<UpdateShiftId>()
            .having((e) => e.shiftId, 'shiftId', null)))).called(1);

    await states.close();
  });
}
