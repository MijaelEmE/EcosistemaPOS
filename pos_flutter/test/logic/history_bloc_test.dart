import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/logic/history_bloc.dart';
import 'package:pos_flutter/logic/history_event.dart';
import 'package:pos_flutter/logic/history_state.dart';

class MockSaleRepository extends Mock implements SaleRepository {}

void main() {
  late SaleRepository repository;
  late HistoryBloc historyBloc;

  setUp(() {
    repository = MockSaleRepository();
    historyBloc = HistoryBloc(repository);
  });

  tearDown(() {
    historyBloc.close();
  });

  final mockSales = [
    Sale(
      id: 'sale-1',
      shiftId: 'shift-1',
      totalCents: 1500,
      createdAt: DateTime.now(),
      payments: '[]',
    ),
  ];

  final mockSaleItems = [
    SaleItem(
      id: 1,
      saleId: 'sale-1',
      productId: 'prod-1',
      productName: 'Product 1',
      quantity: 1,
      priceCents: 1500,
    ),
  ];

  group('HistoryBloc', () {
    blocTest<HistoryBloc, HistoryState>(
      'emits [loading, loaded] when LoadHistory is added',
      build: () {
        when(() => repository.watchSales(query: any(named: 'query')))
            .thenAnswer((_) => Stream.value(mockSales));
        return historyBloc;
      },
      act: (bloc) => bloc.add(LoadHistory()),
      expect: () => [
        predicate<HistoryState>(
            (state) => state.status == HistoryStatus.loading),
        predicate<HistoryState>((state) =>
            state.status == HistoryStatus.loaded && state.sales == mockSales),
      ],
    );

    blocTest<HistoryBloc, HistoryState>(
      'emits [loading, loaded] when SearchHistory is added',
      build: () {
        when(() => repository.watchSales(query: 'test'))
            .thenAnswer((_) => Stream.value(mockSales));
        return historyBloc;
      },
      act: (bloc) => bloc.add(SearchHistory('test')),
      expect: () => [
        predicate<HistoryState>((state) =>
            state.status == HistoryStatus.loading && state.query == 'test'),
        predicate<HistoryState>((state) =>
            state.status == HistoryStatus.loaded && state.sales == mockSales),
      ],
    );

    blocTest<HistoryBloc, HistoryState>(
      'emits [loading, loaded] when SelectSale is successful',
      build: () {
        when(() => repository.getSaleById('sale-1'))
            .thenAnswer((_) async => mockSales.first);
        when(() => repository.getSaleItems('sale-1'))
            .thenAnswer((_) async => mockSaleItems);
        return historyBloc;
      },
      act: (bloc) => bloc.add(SelectSale('sale-1')),
      expect: () => [
        predicate<HistoryState>(
            (state) => state.status == HistoryStatus.loading),
        predicate<HistoryState>((state) =>
            state.status == HistoryStatus.loaded &&
            state.selectedSale == mockSales.first &&
            state.selectedSaleItems == mockSaleItems),
      ],
    );
  });
}
