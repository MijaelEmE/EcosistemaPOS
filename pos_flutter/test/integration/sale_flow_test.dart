import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/ui_legacy/pos/pos_screen.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/product_bloc.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/logic/models/payment_method.dart';
import 'package:pos_flutter/ui_legacy/pos/widgets/product_card.dart';
import 'package:pos_flutter/ui_legacy/pos/widgets/cart_item_tile.dart';
import 'package:pos_flutter/logic/models/cart_item.dart';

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
    registerFallbackValue(
        AddItem(CartItem(productId: '1', name: 'Soda', priceCents: 150)));
  });

  setUp(() {
    saleRepository = MockSaleRepository();
    productRepository = MockProductRepository();

    when(() => productRepository.watchProducts())
        .thenAnswer((_) => Stream.value([]));

    // We'll use a real SaleBloc but a mock ProductBloc to avoid loading issues in tests
    saleBloc = SaleBloc(
      repository: saleRepository,
      productRepository: productRepository,
    );

    productBloc = MockProductBloc();
    when(() => productBloc.state).thenReturn(ProductLoaded([product]));
    when(() => productBloc.stream)
        .thenAnswer((_) => Stream.value(ProductLoaded([product])));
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

  testWidgets('Full sale flow: Add item -> Checkout -> Complete',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    // 1. Verify product is visible
    expect(find.byType(ProductCard), findsOneWidget);
    expect(find.text('Soda'), findsOneWidget);

    // 2. Add Soda to cart
    await tester.tap(find.byType(ProductCard));
    await tester.pump(); // Tap
    await tester.pump(); // Bloc process
    await tester.pump(const Duration(milliseconds: 600)); // SnackBar
    await tester.pumpAndSettle();

    // 3. Verify item is in cart
    expect(find.byType(CartItemTile), findsOneWidget);

    // 4. Tap Checkout
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    // 5. Select Payment and Confirm
    when(() => saleRepository.createSale(
          streamId: any(named: 'streamId'),
          items: any(named: 'items'),
          payments: any(named: 'payments'),
          shiftId: any(named: 'shiftId'),
          customerId: any(named: 'customerId'),
        )).thenAnswer((_) async => Future.value());

    expect(find.text('Finalize Sale'), findsOneWidget);

    await tester.tap(find.text('Efectivo'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Complete Sale'));
    await tester.pumpAndSettle();

    // 6. Verify Sale completed
    expect(find.text('Sale completed successfully!'), findsOneWidget);
    expect(saleBloc.state.status, SaleStatus.completed);
  });
}
