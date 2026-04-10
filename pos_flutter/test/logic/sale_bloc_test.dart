import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';
import 'package:pos_flutter/logic/models/cart_item.dart';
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

  group('SaleBloc', () {
    final item = CartItem(
      productId: 'prod-1',
      name: 'Test Product',
      priceCents: 1000,
      quantity: 1,
    );

    blocTest<SaleBloc, SaleState>(
      'adds item to cart',
      build: () => saleBloc,
      act: (bloc) => bloc.add(AddItem(item)),
      expect: () => [
        predicate<SaleState>((state) =>
            state.items.length == 1 && state.items.first.productId == 'prod-1'),
      ],
    );

    blocTest<SaleBloc, SaleState>(
      'completes sale successfully',
      build: () {
        when(() => repository.createSale(any(), any()))
            .thenAnswer((_) async => Future.value());
        return saleBloc;
      },
      seed: () => SaleState(items: [item], status: SaleStatus.checkout),
      act: (bloc) => bloc.add(ConfirmPayment(PaymentMethod.cash)),
      expect: () => [
        predicate<SaleState>((state) =>
            state.status == SaleStatus.completed &&
            state.paymentMethod == PaymentMethod.cash),
      ],
      verify: (_) {
        verify(() => repository.createSale(any(), any())).called(1);
      },
    );
  });
}
