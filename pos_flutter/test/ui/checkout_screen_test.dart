import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/ui/features/checkout/checkout_screen.dart';
import 'package:pos_flutter/ui/features/checkout/widgets/amount_entry_dialog.dart';
import 'package:pos_flutter/ui/features/checkout/widgets/payment_list.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/models/payment_method.dart';
import 'package:pos_flutter/logic/models/cart_item.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';
import 'package:pos_flutter/ui/core/typography.dart';

class MockSaleRepository extends Mock implements SaleRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late SaleRepository saleRepository;
  late ProductRepository productRepository;
  late SaleBloc saleBloc;

  setUpAll(() {
    AppTypography.useGoogleFonts = false;
  });

  setUp(() {
    saleRepository = MockSaleRepository();
    productRepository = MockProductRepository();
    when(() => productRepository.watchProducts())
        .thenAnswer((_) => Stream.value([]));
    saleBloc = SaleBloc(
        repository: saleRepository, productRepository: productRepository);
  });

  Widget createWidgetUnderTest() {
    return BlocProvider<SaleBloc>.value(
      value: saleBloc,
      child: const MaterialApp(
        home: CheckoutScreen(),
      ),
    );
  }

  void _setSurfaceSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
  }

  testWidgets('CheckoutScreen shows total and payment methods', (tester) async {
    _setSurfaceSize(tester);
    final item =
        CartItem(productId: '1', name: 'Soda', priceCents: 1000, quantity: 1);
    saleBloc.emit(SaleState(
        items: [item], status: SaleStatus.checkout, shiftId: 'shift-1'));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Total: 1000 + 10% tax = 1100 cents = $11.00
    expect(find.text('Total a pagar'), findsOneWidget);
    expect(find.textContaining('11.00'), findsWidgets);
    expect(find.text('Efectivo'), findsOneWidget);
    expect(find.text('Tarjeta'), findsOneWidget);
  });

  testWidgets('Tapping a payment method opens AmountEntryDialog',
      (tester) async {
    _setSurfaceSize(tester);
    final item =
        CartItem(productId: '1', name: 'Soda', priceCents: 1000, quantity: 1);
    saleBloc.emit(SaleState(
        items: [item], status: SaleStatus.checkout, shiftId: 'shift-1'));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Efectivo'));
    await tester.pumpAndSettle();

    expect(find.byType(AmountEntryDialog), findsOneWidget);
  });

  testWidgets('Selecting a payment method updates payment list',
      (tester) async {
    _setSurfaceSize(tester);
    final item =
        CartItem(productId: '1', name: 'Soda', priceCents: 1000, quantity: 1);
    saleBloc.emit(SaleState(
        items: [item], status: SaleStatus.checkout, shiftId: 'shift-1'));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Efectivo'));
    await tester.pumpAndSettle();

    // In the dialog, tap AGREGAR (it should have the full amount by default)
    await tester.tap(find.text('AGREGAR'));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentList), findsOneWidget);
    expect(find.text('Efectivo'), findsWidgets);
    expect(find.textContaining('11.00'), findsWidgets);
  });
}
