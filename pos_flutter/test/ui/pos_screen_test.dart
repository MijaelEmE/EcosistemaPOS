import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/ui_legacy/pos/pos_screen.dart';
import 'package:pos_flutter/ui_legacy/pos/layout/pos_tablet_view.dart';
import 'package:pos_flutter/ui_legacy/pos/layout/pos_mobile_view.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/product_bloc.dart';

class MockSaleBloc extends Mock implements SaleBloc {}

class MockProductBloc extends Mock implements ProductBloc {}

void main() {
  late SaleBloc saleBloc;
  late ProductBloc productBloc;

  setUp(() {
    saleBloc = MockSaleBloc();
    productBloc = MockProductBloc();

    when(() => saleBloc.state).thenReturn(SaleState());
    when(() => saleBloc.stream).thenAnswer((_) => Stream.value(SaleState()));

    when(() => productBloc.state).thenReturn(ProductInitial());
    when(() => productBloc.stream)
        .thenAnswer((_) => Stream.value(ProductInitial()));
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<SaleBloc>.value(value: saleBloc),
          BlocProvider<ProductBloc>.value(value: productBloc),
        ],
        child: const PosScreen(),
      ),
    );
  }

  testWidgets('shows PosTabletView on large screens', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.byType(PosTabletView), findsOneWidget);
    expect(find.byType(PosMobileView), findsNothing);

    addTearDown(tester.view.resetPhysicalSize);
  });

  testWidgets('shows PosMobileView on small screens', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.byType(PosMobileView), findsOneWidget);
    expect(find.byType(PosTabletView), findsNothing);

    addTearDown(tester.view.resetPhysicalSize);
  });
}
