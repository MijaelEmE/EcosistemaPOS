import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/ui_legacy/pos/pos_screen.dart';
import 'package:pos_flutter/ui_legacy/pos/widgets/mobile_header.dart';
import 'package:pos_flutter/ui_legacy/pos/checkout_view.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/product_bloc.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/logic/models/payment_method.dart';
import 'package:pos_flutter/logic/models/cart_item.dart';
import 'dart:async';

class MockSaleRepository extends Mock implements SaleRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

class MockProductBloc extends Mock implements ProductBloc {}

class MockSaleBloc extends Mock implements SaleBloc {}

void main() {
  late SaleRepository saleRepository;
  late ProductRepository productRepository;
  late SaleBloc saleBloc;
  late ProductBloc productBloc;

  final product = Product(
    id: '1',
    sku: 'SODA-1',
    name: 'Soda',
    priceCents: 150,
    category: 'Drinks',
    stockQuantity: 10,
  );

  setUpAll(() {
    registerFallbackValue(PaymentMethod.cash);
  });

  setUp(() {
    saleRepository = MockSaleRepository();
    productRepository = MockProductRepository();
    saleBloc = MockSaleBloc();
    productBloc = MockProductBloc();

    when(() => productBloc.state).thenReturn(ProductLoaded([product]));
    when(() => productBloc.stream)
        .thenAnswer((_) => Stream.value(ProductLoaded([product])));

    when(() => saleBloc.state).thenReturn(SaleState());
    when(() => saleBloc.stream).thenAnswer((_) => Stream.value(SaleState()));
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

  testWidgets('MobileHeader is present on mobile devices', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    expect(find.byType(MobileHeader), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
  });

  testWidgets('MobileHeader is absent on tablets', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    expect(find.byType(MobileHeader), findsNothing);

    addTearDown(tester.view.resetPhysicalSize);
  });

  testWidgets('Full sale flow on mobile: Add item -> Charge -> Finish',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final stateController = StreamController<SaleState>.broadcast();
    when(() => saleBloc.stream).thenAnswer((_) => stateController.stream);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    // 1. Add item (simulated by state change)
    final cartItem = CartItem(productId: '1', name: 'Soda', priceCents: 150);
    final checkoutState = SaleState(
      items: [cartItem],
      status: SaleStatus.checkout,
    );

    when(() => saleBloc.state).thenReturn(checkoutState);
    stateController.add(checkoutState);
    await tester.pumpAndSettle();

    // 2. Verify CheckoutView is shown
    expect(find.byType(CheckoutView), findsOneWidget);

    // 3. Select Payment and Confirm
    when(() => saleRepository.createSale(
          streamId: any(named: 'streamId'),
          items: any(named: 'items'),
          payments: any(named: 'payments'),
          shiftId: any(named: 'shiftId'),
          customerId: any(named: 'customerId'),
        )).thenAnswer((_) async => Future.value());

    await tester.tap(find.text('Efectivo'));
    await tester.pumpAndSettle();

    final completedState = SaleState(
      items: [cartItem],
      status: SaleStatus.completed,
      paymentMethod: PaymentMethod.cash,
    );

    when(() => saleBloc.state).thenReturn(completedState);
    stateController.add(completedState);
    await tester.pumpAndSettle();

    // 4. Verify Sale completed snackbar/message
    expect(find.text('Sale completed successfully!'), findsOneWidget);

    stateController.close();
  });
}
