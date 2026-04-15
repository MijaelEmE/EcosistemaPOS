import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/ui/features/catalog/catalog_screen.dart';
import 'package:pos_flutter/ui/shell/main_navigation_shell.dart';
import 'package:pos_flutter/ui/shared/widgets/product_tile.dart';
import 'package:pos_flutter/ui/shared/widgets/minimal_button.dart';
import 'package:pos_flutter/ui/features/checkout/checkout_screen.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/product_bloc.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/logic/models/payment_method.dart';
import 'package:pos_flutter/logic/models/cart_item.dart';

class MockSaleRepository extends Mock implements SaleRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

class MockProductBloc extends Mock implements ProductBloc {}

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

    saleBloc = SaleBloc(
      repository: saleRepository,
      productRepository: productRepository,
    );
    saleBloc.add(UpdateShiftId('shift-123'));

    productBloc = MockProductBloc();
    when(() => productBloc.state).thenReturn(ProductLoaded([product]));
    when(() => productBloc.stream)
        .thenAnswer((_) => Stream.value(ProductLoaded([product])));
  });

  Widget createWidgetUnderTest() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SaleBloc>.value(value: saleBloc),
        BlocProvider<ProductBloc>.value(value: productBloc),
      ],
      child: const MaterialApp(
        home: MainNavigationShell(
          destinations: [
            MainNavigationDestination(
              label: 'Venta',
              icon: Icons.shopping_cart_outlined,
              screen: CatalogScreen(),
            ),
          ],
        ),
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
    expect(find.byType(ProductTile), findsOneWidget);
    expect(find.text('Soda'), findsOneWidget);

    // 2. Add Soda to cart
    await tester.tap(find.byType(ProductTile));
    await tester.pump(); // Tap
    await tester.pump(); // Bloc process
    await tester.pumpAndSettle();

    // 3. Open cart drawer
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // 4. Tap COBRAR
    await tester.tap(find.text('COBRAR'));
    await tester.pump(); // Close drawer
    await tester.pump(); // Start navigation
    await tester.pumpAndSettle();

    // 5. Select Payment and Confirm
    when(() => saleRepository.createSale(
          streamId: any(named: 'streamId'),
          items: any(named: 'items'),
          payments: any(named: 'payments'),
          shiftId: any(named: 'shiftId'),
          customerId: any(named: 'customerId'),
        )).thenAnswer((_) async => Future.value());

    expect(find.byType(CheckoutScreen), findsOneWidget);

    // Select Payment
    await tester.tap(find.widgetWithText(MinimalButton, 'Efectivo'));
    await tester.pumpAndSettle();
    expect(saleBloc.state.payments.length, 1);
    expect(saleBloc.state.isPaidInFull, true);

    // Finalize Sale (Confirm Payment)
    saleBloc.add(ConfirmPayment(PaymentMethod.cash));
    await tester.pumpAndSettle();
    await tester
        .pump(const Duration(seconds: 1)); // Give it time to finish async work

    // 6. Verify Sale completed
    expect(saleBloc.state.status, SaleStatus.draft);
  });
}
