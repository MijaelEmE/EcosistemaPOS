import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/shift_bloc.dart';
import 'package:pos_flutter/logic/shift_state.dart';
import 'package:pos_flutter/ui/shell/main_navigation_shell.dart';
import 'package:pos_flutter/ui/shell/widgets/app_drawer.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:pos_flutter/logic/shift_event.dart';
import 'package:pos_flutter/logic/sale_event.dart';

class MockShiftBloc extends MockBloc<ShiftEvent, ShiftState>
    implements ShiftBloc {}

class MockSaleBloc extends MockBloc<SaleEvent, SaleState> implements SaleBloc {}

void main() {
  late ShiftBloc shiftBloc;
  late SaleBloc saleBloc;

  setUp(() {
    shiftBloc = MockShiftBloc();
    saleBloc = MockSaleBloc();

    when(() => shiftBloc.state).thenReturn(ShiftState());
    when(() => saleBloc.state).thenReturn(SaleState());

    when(() => shiftBloc.stream).thenAnswer((_) => Stream.empty());
    when(() => saleBloc.stream).thenAnswer((_) => Stream.empty());
  });

  testWidgets('MainNavigationShell can open AppDrawer and see navigation items',
      (tester) async {
    // 1. Arrange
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
                label: 'Catalog',
                icon: Icons.storefront,
                screen: Center(child: Text('Catalog Body')),
              ),
            ],
          ),
        ),
      ),
    );

    // 2. Act: Open drawer
    // The shell has a Scaffold, we can use ScaffoldState to open it.
    // However, in a real scenario, there should be a button in the CatalogScreen to open it.
    // For now, let's open it manually via the scaffold key or finding the scaffold.
    final scaffoldState = tester.state<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();

    // 3. Assert: Verify drawer items
    expect(find.byType(AppDrawer), findsOneWidget);
    expect(find.text('Caja'), findsOneWidget);
    expect(find.text('Historial'), findsOneWidget);
    expect(find.text('Configuración'), findsOneWidget);
  });
}
