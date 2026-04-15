import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/ui/shell/main_navigation_shell.dart';
import 'package:pos_flutter/ui/features/catalog/catalog_screen.dart';
import 'package:pos_flutter/ui/features/shift/shift_screen.dart';
import 'package:pos_flutter/ui/features/history/history_screen.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/product_bloc.dart';
import 'package:pos_flutter/logic/shift_bloc.dart';
import 'package:pos_flutter/logic/shift_state.dart';
import 'package:pos_flutter/logic/history_bloc.dart';
import 'package:pos_flutter/logic/history_state.dart';

class MockSaleBloc extends Mock implements SaleBloc {}

class MockProductBloc extends Mock implements ProductBloc {}

class MockShiftBloc extends Mock implements ShiftBloc {}

class MockHistoryBloc extends Mock implements HistoryBloc {}

void main() {
  late SaleBloc saleBloc;
  late ProductBloc productBloc;
  late ShiftBloc shiftBloc;
  late HistoryBloc historyBloc;

  setUp(() {
    saleBloc = MockSaleBloc();
    productBloc = MockProductBloc();
    shiftBloc = MockShiftBloc();
    historyBloc = MockHistoryBloc();

    when(() => saleBloc.state).thenReturn(SaleState());
    when(() => saleBloc.stream).thenAnswer((_) => Stream.value(SaleState()));

    when(() => productBloc.state).thenReturn(ProductInitial());
    when(() => productBloc.stream)
        .thenAnswer((_) => Stream.value(ProductInitial()));

    when(() => shiftBloc.state).thenReturn(ShiftState());
    when(() => shiftBloc.stream).thenAnswer((_) => Stream.value(ShiftState()));

    when(() => historyBloc.state).thenReturn(HistoryState());
    when(() => historyBloc.stream)
        .thenAnswer((_) => Stream.value(HistoryState()));
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<SaleBloc>.value(value: saleBloc),
          BlocProvider<ProductBloc>.value(value: productBloc),
          BlocProvider<ShiftBloc>.value(value: shiftBloc),
          BlocProvider<HistoryBloc>.value(value: historyBloc),
        ],
        child: const MainNavigationShell(
          destinations: [
            MainNavigationDestination(
              label: 'Venta',
              icon: Icons.shopping_cart,
              screen: CatalogScreen(),
            ),
            MainNavigationDestination(
              label: 'Caja',
              icon: Icons.account_balance_wallet,
              screen: ShiftScreen(),
            ),
            MainNavigationDestination(
              label: 'Historial',
              icon: Icons.history,
              screen: HistoryScreen(),
            ),
          ],
        ),
      ),
    );
  }

  testWidgets(
      'Tablet layout: Sidebar is visible and Shift Screen is accessible',
      (tester) async {
    // Set width to 1000px (Tablet/Desktop)
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    // Verify NavigationRail is visible
    expect(find.byType(NavigationRail), findsOneWidget);
    // Verify NavigationBar is not visible
    expect(find.byType(NavigationBar), findsNothing);

    // Verify "Caja" icon is present in NavigationRail
    expect(find.text('Caja'), findsOneWidget);

    // Tap on "Caja"
    await tester.tap(find.text('Caja'));
    await tester.pumpAndSettle();

    // Verify ShiftScreen is shown
    expect(find.byType(ShiftScreen), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
  });

  testWidgets(
      'Mobile layout: NavigationBar is visible and Shift Screen is accessible',
      (tester) async {
    // Set width to 400px (Mobile)
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    // Verify NavigationBar is visible
    expect(find.byType(NavigationBar), findsOneWidget);
    // Verify NavigationRail is not visible
    expect(find.byType(NavigationRail), findsNothing);

    // Verify "Caja" item is present in NavigationBar
    expect(find.text('Caja'), findsOneWidget);

    // Tap on "Caja"
    await tester.tap(find.text('Caja'));
    await tester.pumpAndSettle();

    // Verify ShiftScreen is shown
    expect(find.byType(ShiftScreen), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
  });
}
