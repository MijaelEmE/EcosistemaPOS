import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/ui_legacy/widgets/responsive_scaffold.dart';
import 'package:pos_flutter/ui_legacy/widgets/charge_button.dart';
import 'package:pos_flutter/ui_legacy/pos/pos_screen.dart';
import 'package:pos_flutter/ui_legacy/shift/shift_management_screen.dart';
import 'package:pos_flutter/ui_legacy/history/history_screen.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/product_bloc.dart';
import 'package:pos_flutter/logic/shift_bloc.dart';
import 'package:pos_flutter/logic/shift_state.dart';
import 'package:pos_flutter/logic/history_bloc.dart';
import 'package:pos_flutter/logic/history_state.dart';
import 'package:pos_flutter/logic/models/cart_item.dart';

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
        child: const ResponsiveScaffold(
          destinations: [
            NavigationDestinationData(
              label: 'Venta',
              icon: Icons.shopping_cart,
              screen: PosScreen(),
            ),
            NavigationDestinationData(
              label: 'Caja',
              icon: Icons.account_balance_wallet,
              screen: ShiftManagementScreen(),
            ),
            NavigationDestinationData(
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
      'Tablet layout: Sidebar is visible and Shift Management is accessible',
      (tester) async {
    // Set width to 1000px (Tablet/Desktop)
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    // Verify NavigationRail is visible
    expect(find.byType(NavigationRail), findsOneWidget);
    // Verify BottomNavigationBar is not visible
    expect(find.byType(BottomNavigationBar), findsNothing);

    // Verify "Caja" icon is present in NavigationRail
    expect(find.text('Caja'), findsOneWidget);

    // Tap on "Caja"
    await tester.tap(find.text('Caja'));
    await tester.pumpAndSettle();

    // Verify ShiftManagementScreen is shown
    expect(find.byType(ShiftManagementScreen), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
  });

  testWidgets(
      'Mobile layout: BottomNav is visible and Shift Management is accessible',
      (tester) async {
    // Set width to 400px (Mobile)
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    // Verify BottomNavigationBar is visible
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    // Verify NavigationRail is not visible
    expect(find.byType(NavigationRail), findsNothing);

    // Verify "Caja" item is present in BottomNavigationBar
    expect(find.text('Caja'), findsOneWidget);

    // Tap on "Caja"
    await tester.tap(find.text('Caja'));
    await tester.pumpAndSettle();

    // Verify ShiftManagementScreen is shown
    expect(find.byType(ShiftManagementScreen), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
  });

  testWidgets('COBRAR button is consistent across layouts', (tester) async {
    // 1. Check Tablet
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1.0;

    final state = SaleState(
      shiftId: 'shift-1',
      items: [
        CartItem(productId: '1', name: 'Prod 1', quantity: 1, priceCents: 1000)
      ],
    );
    when(() => saleBloc.state).thenReturn(state);
    when(() => saleBloc.stream).thenAnswer((_) => Stream.value(state));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Verify ChargeButton exists
    expect(find.byType(ChargeButton), findsOneWidget);

    final textWidget = tester.widget<Text>(find.descendant(
        of: find.byType(ChargeButton), matching: find.byType(Text)));
    print('ChargeButton text: ${textWidget.data}');

    expect(find.textContaining('COBRAR'), findsOneWidget);

    // 2. Check Mobile
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Verify ChargeButton exists and has correct text in Tablet
    expect(find.byType(ChargeButton), findsOneWidget);
    expect(find.textContaining('COBRAR'), findsOneWidget);

    // 2. Check Mobile
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Verify ChargeButton exists and has correct text in Mobile
    expect(find.byType(ChargeButton), findsOneWidget);
    expect(find.textContaining('COBRAR'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
  });
}
