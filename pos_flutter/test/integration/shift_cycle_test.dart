import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/repository/shift_repository.dart';
import 'package:pos_flutter/logic/history_bloc.dart';
import 'package:pos_flutter/logic/history_event.dart';
import 'package:pos_flutter/logic/history_state.dart';
import 'package:pos_flutter/logic/models/cart_item.dart';
import 'package:pos_flutter/logic/models/payment.dart';
import 'package:pos_flutter/logic/models/payment_method.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/shift_bloc.dart';
import 'package:pos_flutter/logic/shift_event.dart';
import 'package:pos_flutter/logic/shift_state.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';

class MockShiftRepository extends Mock implements ShiftRepository {}

class MockSaleRepository extends Mock implements SaleRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late ShiftRepository shiftRepository;
  late SaleRepository saleRepository;
  late ProductRepository productRepository;
  late ShiftBloc shiftBloc;
  late SaleBloc saleBloc;
  late HistoryBloc historyBloc;

  setUpAll(() {
    registerFallbackValue(PaymentMethod.cash);
    registerFallbackValue(Payment(method: PaymentMethod.cash, amountCents: 0));
  });

  setUp(() {
    shiftRepository = MockShiftRepository();
    saleRepository = MockSaleRepository();
    productRepository = MockProductRepository();

    when(() => productRepository.watchProducts())
        .thenAnswer((_) => Stream.value([]));

    shiftBloc = ShiftBloc(repository: shiftRepository);
    saleBloc = SaleBloc(
        repository: saleRepository, productRepository: productRepository);
    historyBloc = HistoryBloc(saleRepository);
  });

  test('Full Shift Cycle Integration Test (Phase 5.2)', () async {
    final startTime = DateTime.now();
    final mockShift = Shift(
      id: 'shift-123',
      userId: 'admin',
      startTime: startTime,
      initialBalanceCents: 1000,
      status: 'OPEN',
    );

    final mockSale = Sale(
      id: 'sale-456',
      shiftId: 'shift-123',
      totalCents: 2200, // 2000 + 10% tax
      createdAt: DateTime.now(),
      payments: '[]',
      customerId: 'cust-789',
    );

    // 1. Start Shift
    when(() => shiftRepository.startShift(1000)).thenAnswer((_) async {});
    when(() => shiftRepository.getCurrentShift())
        .thenAnswer((_) async => mockShift);

    shiftBloc.add(StartShift(1000));
    await expectLater(
        shiftBloc.stream, emitsThrough(predicate<ShiftState>((s) => s.isOpen)));
    expect(shiftBloc.state.currentShift?.id, 'shift-123');

    // 2. Perform a sale with Fiado (Credit)
    saleBloc.add(UpdateShiftId('shift-123'));
    saleBloc.add(AddItem(
        CartItem(productId: 'p1', name: 'Product 1', priceCents: 2000)));

    // Wait for the state to update
    await expectLater(saleBloc.stream,
        emitsThrough(predicate<SaleState>((s) => s.items.isNotEmpty)));

    saleBloc.add(StartCheckout());
    await expectLater(
        saleBloc.stream,
        emitsThrough(
            predicate<SaleState>((s) => s.status == SaleStatus.checkout)));

    saleBloc.add(SetCustomer('cust-789'));
    saleBloc.add(
        AddPayment(Payment(method: PaymentMethod.credit, amountCents: 2200)));
    await expectLater(saleBloc.stream,
        emitsThrough(predicate<SaleState>((s) => s.payments.isNotEmpty)));

    when(() => saleRepository.createSale(
          streamId: any(named: 'streamId'),
          items: any(named: 'items'),
          payments: any(named: 'payments'),
          shiftId: 'shift-123',
          customerId: 'cust-789',
        )).thenAnswer((_) async => 'sale-456');

    saleBloc.add(ConfirmPayment(PaymentMethod.credit));
    await expectLater(
        saleBloc.stream,
        emitsThrough(
            predicate<SaleState>((s) => s.status == SaleStatus.completed)));

    // 3. Verify local History
    when(() => saleRepository.watchSales(query: any(named: 'query')))
        .thenAnswer((_) => Stream.value([mockSale]));

    historyBloc.add(LoadHistory());
    await expectLater(
        historyBloc.stream,
        emitsThrough(
            predicate<HistoryState>((s) => s.status == HistoryStatus.loaded)));
    expect(historyBloc.state.sales.length, 1);
    expect(historyBloc.state.sales.first.id, 'sale-456');

    // 4. End Shift
    when(() => shiftRepository.endShift('shift-123', 5000))
        .thenAnswer((_) async {});

    shiftBloc.add(EndShift(5000));
    await expectLater(
        shiftBloc.stream,
        emitsThrough(
            predicate<ShiftState>((s) => s.status == ShiftStatus.closed)));
    expect(shiftBloc.state.currentShift, null);
  });
}
