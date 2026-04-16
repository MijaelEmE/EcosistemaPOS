import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';
import 'package:pos_flutter/logic/models/cart_item.dart';
import 'package:pos_flutter/logic/models/payment.dart';
import 'package:pos_flutter/logic/models/payment_method.dart';
import 'package:pos_flutter/data/local/db.dart';

class MockSaleRepository extends Mock implements SaleRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late SaleRepository repository;
  late ProductRepository productRepository;
  late SaleBloc saleBloc;

  setUpAll(() {
    registerFallbackValue(PaymentMethod.cash);
  });

  setUp(() {
    repository = MockSaleRepository();
    productRepository = MockProductRepository();

    when(() => productRepository.watchProducts())
        .thenAnswer((_) => Stream.value([]));

    saleBloc = SaleBloc(
      repository: repository,
      productRepository: productRepository,
    );
  });

  tearDown(() {
    saleBloc.close();
  });

  group('SaleBloc - Financial Math (Phase 5.1)', () {
    test('Scenario 2.1: Subtotal calculation', () {
      final soda = CartItem(
        productId: 'soda',
        name: 'Soda',
        priceCents: 150,
        quantity: 2,
      );
      final bread = CartItem(
        productId: 'bread',
        name: 'Bread',
        priceCents: 200,
        quantity: 1,
      );

      final state = SaleState(items: [soda, bread]);

      expect(state.grossSubtotalCents, 500);
    });

    test('Scenario 2.2: Taxes calculation', () {
      final state = SaleState(items: [
        CartItem(productId: 'item', name: 'Item', priceCents: 500, quantity: 1)
      ]);

      expect(state.grossSubtotalCents, 500);
      expect(state.taxCents, 50);
    });

    test('Scenario 2.3: Total calculation', () {
      final item = CartItem(
        productId: 'item',
        name: 'Item',
        priceCents: 500,
        quantity: 1,
        discountCents: 100,
      );

      final state = SaleState(items: [item]);

      // Gross Subtotal: 500
      // Tax (10%): 50
      // Discount: 100
      // Total: 500 + 50 - 100 = 450
      expect(state.grossSubtotalCents, 500);
      expect(state.taxCents, 50);
      expect(state.totalDiscountCents, 100);
      expect(state.totalCents, 450);
    });
  });

  group('SaleBloc - State Transitions (Phase 5.2)', () {
    final item = CartItem(
      productId: 'prod-1',
      name: 'Test Product',
      priceCents: 1000,
      quantity: 1,
    );

    blocTest<SaleBloc, SaleState>(
      'Scenario 3.1: Draft to Checkout',
      build: () => saleBloc,
      seed: () => SaleState(
        items: [item],
        status: SaleStatus.draft,
        shiftId: 'shift-1',
      ),
      act: (bloc) => bloc.add(StartCheckout()),
      expect: () => [
        predicate<SaleState>((state) => state.status == SaleStatus.checkout),
      ],
    );

    blocTest<SaleBloc, SaleState>(
      'Scenario 3.2: Checkout to Completed (via ConfirmPayment)',
      build: () {
        when(() => repository.createSale(
              streamId: any(named: 'streamId'),
              items: any(named: 'items'),
              payments: any(named: 'payments'),
              shiftId: any(named: 'shiftId'),
              customerId: any(named: 'customerId'),
            )).thenAnswer((_) async => 'sale-123');
        return saleBloc;
      },
      seed: () => SaleState(
        items: [item],
        status: SaleStatus.checkout,
        shiftId: 'shift-1',
        payments: [Payment(method: PaymentMethod.cash, amountCents: 1100)],
      ),
      act: (bloc) => bloc.add(ConfirmPayment(PaymentMethod.cash)),
      expect: () => [
        predicate<SaleState>((state) =>
            state.status == SaleStatus.completed &&
            state.paymentMethod == PaymentMethod.cash),
      ],
      verify: (_) {
        verify(() => repository.createSale(
              streamId: any(named: 'streamId'),
              items: any(named: 'items'),
              payments: any(named: 'payments'),
              shiftId: 'shift-1',
              customerId: any(named: 'customerId'),
            )).called(1);
      },
    );

    blocTest<SaleBloc, SaleState>(
      'Scenario 3.3: Processing/Failure transition (simulate error)',
      build: () {
        when(() => repository.createSale(
              streamId: any(named: 'streamId'),
              items: any(named: 'items'),
              payments: any(named: 'payments'),
              shiftId: any(named: 'shiftId'),
              customerId: any(named: 'customerId'),
            )).thenThrow(Exception('DB Error'));
        return saleBloc;
      },
      seed: () => SaleState(
          items: [item], status: SaleStatus.checkout, shiftId: 'shift-1'),
      act: (bloc) {
        bloc.add(
            AddPayment(Payment(method: PaymentMethod.cash, amountCents: 1100)));
        bloc.add(ConfirmPayment(PaymentMethod.card));
      },
      expect: () => [
        predicate<SaleState>((state) => state.payments.length == 1),
        predicate<SaleState>((state) =>
            state.status == SaleStatus.failure &&
            state.error!.contains('DB Error')),
      ],
    );

    blocTest<SaleBloc, SaleState>(
      'Task 5.3: Fiado (Credit) requires Customer ID',
      build: () => saleBloc,
      seed: () => SaleState(
        items: [item],
        status: SaleStatus.checkout,
        shiftId: 'shift-1',
        customerId: null, // No customer selected
      ),
      act: (bloc) => bloc.add(AddPayment(
        Payment(method: PaymentMethod.credit, amountCents: 1100),
      )),
      expect: () => [
        predicate<SaleState>((state) =>
            state.status == SaleStatus.failure &&
            state.error == 'El pago fiado requiere seleccionar un cliente'),
      ],
    );

    group('SaleBloc - Split Payments', () {
      final item = CartItem(
        productId: 'prod-1',
        name: 'Test Product',
        priceCents: 1000,
        quantity: 1,
      );

      blocTest<SaleBloc, SaleState>(
        'Multiple payments should accumulate and allow completion',
        build: () {
          when(() => repository.createSale(
                streamId: any(named: 'streamId'),
                items: any(named: 'items'),
                payments: any(named: 'payments'),
                shiftId: any(named: 'shiftId'),
                customerId: any(named: 'customerId'),
              )).thenAnswer((_) async => 'sale-123');
          return saleBloc;
        },
        seed: () => SaleState(
          items: [item],
          status: SaleStatus.checkout,
          shiftId: 'shift-1',
        ),
        act: (bloc) {
          bloc.add(AddPayment(
              Payment(method: PaymentMethod.cash, amountCents: 500)));
          bloc.add(AddPayment(
              Payment(method: PaymentMethod.card, amountCents: 600)));
          bloc.add(ConfirmPayment(PaymentMethod.cash));
        },
        expect: () => [
          predicate<SaleState>(
              (state) => state.payments.length == 1 && state.paidCents == 500),
          predicate<SaleState>(
              (state) => state.payments.length == 2 && state.paidCents == 1100),
          predicate<SaleState>((state) => state.status == SaleStatus.completed),
        ],
      );

      blocTest<SaleBloc, SaleState>(
        'Partial payment should prevent completion',
        build: () => saleBloc,
        seed: () => SaleState(
          items: [item],
          status: SaleStatus.checkout,
          shiftId: 'shift-1',
        ),
        act: (bloc) {
          bloc.add(AddPayment(
              Payment(method: PaymentMethod.cash, amountCents: 500)));
          bloc.add(ConfirmPayment(PaymentMethod.cash));
        },
        expect: () => [
          predicate<SaleState>(
              (state) => state.payments.length == 1 && state.paidCents == 500),
          predicate<SaleState>((state) =>
              state.status == SaleStatus.failure &&
              state.error == 'El pago está incompleto'),
        ],
      );
    });
  });
}
