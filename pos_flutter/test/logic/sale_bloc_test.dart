import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';

class MockSaleRepository extends Mock implements SaleRepository {}

void main() {
  late SaleRepository repository;
  late SaleBloc saleBloc;

  setUp(() {
    repository = MockSaleRepository();
    saleBloc = SaleBloc(repository);
  });

  tearDown(() {
    saleBloc.close();
  });

  group('SaleBloc', () {
    final items = [
      {'product_id': 'prod-1', 'quantity': 2}
    ];

    blocTest<SaleBloc, SaleState>(
      'emits [SaleLoading, SaleSuccess] when CreateSaleEvent is added successfully',
      build: () {
        when(() => repository.createSale(any(), any()))
            .thenAnswer((_) async => Future.value());
        return saleBloc;
      },
      act: (bloc) => bloc.add(CreateSaleEvent(items)),
      expect: () => [
        isA<SaleLoading>(),
        isA<SaleSuccess>(),
      ],
      verify: (_) {
        verify(() => repository.createSale(any(), items)).called(1);
      },
    );

    blocTest<SaleBloc, SaleState>(
      'emits [SaleLoading, SaleFailure] when repository throws error',
      build: () {
        when(() => repository.createSale(any(), any()))
            .thenThrow(Exception('Database error'));
        return saleBloc;
      },
      act: (bloc) => bloc.add(CreateSaleEvent(items)),
      expect: () => [
        isA<SaleLoading>(),
        isA<SaleFailure>(),
      ],
    );
  });
}
