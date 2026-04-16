import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/repository/payment_method_repository.dart';
import 'package:pos_flutter/data/sync/sync_service.dart';
import 'package:pos_flutter/data/local/db.dart';

class MockSaleRepository extends Mock implements SaleRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

class MockPaymentMethodRepository extends Mock
    implements PaymentMethodRepository {}

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late SaleRepository repository;
  late ProductRepository productRepository;
  late PaymentMethodRepository paymentMethodRepository;
  late http.Client httpClient;
  late SyncService syncService;

  setUpAll(() {
    registerFallbackValue(Uri());
    registerFallbackValue(<Product>[]);
  });

  setUp(() {
    repository = MockSaleRepository();
    productRepository = MockProductRepository();
    paymentMethodRepository = MockPaymentMethodRepository();
    httpClient = MockHttpClient();
    syncService = SyncService(
        repository, productRepository, paymentMethodRepository,
        baseUrl: 'http://localhost:8080', client: httpClient);
    SharedPreferences.setMockInitialValues({});
  });

  group('SyncService', () {
    test('handles 409 Conflict response by not marking events as synced',
        () async {
      final unsyncedEvents = [
        LocalEvent(
          id: 1,
          eventId: 'event-1',
          streamId: 'stream-1',
          version: 1,
          type: 'SaleCreated',
          payload: '{}',
          isSynced: false,
          createdAt: DateTime.now(),
        ),
      ];

      when(() => repository.getUnsyncedEvents())
          .thenAnswer((_) async => unsyncedEvents);

      when(() => httpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response('Conflict', 409));

      await syncService.syncPendingEvents();

      // Verify markAsSynced was NEVER called
      verifyNever(() => repository.markAsSynced(any()));
    });

    test('marks events as synced on 200 OK', () async {
      final unsyncedEvents = [
        LocalEvent(
          id: 1,
          eventId: 'event-1',
          streamId: 'stream-1',
          version: 1,
          type: 'SaleCreated',
          payload: '{}',
          isSynced: false,
          createdAt: DateTime.now(),
        ),
      ];

      when(() => repository.getUnsyncedEvents())
          .thenAnswer((_) async => unsyncedEvents);
      when(() => repository.markAsSynced(any()))
          .thenAnswer((_) async => Future.value());

      when(() => httpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response('', 200));

      await syncService.syncPendingEvents();

      // Verify markAsSynced was called for the event
      verify(() => repository.markAsSynced(1)).called(1);
    });

    group('pullProducts', () {
      test('fetches and upserts products when no last sync exists', () async {
        final productsData = [
          {
            'id': '1',
            'sku': 'SKU1',
            'name': 'Product 1',
            'price_cents': 100,
            'category': 'Electronics',
            'stock_quantity': 10,
          }
        ];

        when(() => httpClient.get(any())).thenAnswer(
            (_) async => http.Response(jsonEncode(productsData), 200));
        when(() => productRepository.upsertProducts(any()))
            .thenAnswer((_) async => Future.value());

        await syncService.pullProducts();

        final captured =
            verify(() => httpClient.get(captureAny())).captured.first as Uri;
        expect(captured.queryParameters.containsKey('since'), isFalse);

        verify(() => productRepository.upsertProducts(any())).called(1);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('last_product_sync'), isNotNull);
      });

      test('includes since parameter when last sync exists', () async {
        final lastSync = '2026-04-10T10:00:00Z';
        SharedPreferences.setMockInitialValues({'last_product_sync': lastSync});

        when(() => httpClient.get(any()))
            .thenAnswer((_) async => http.Response('[]', 200));

        await syncService.pullProducts();

        final captured =
            verify(() => httpClient.get(captureAny())).captured.first as Uri;
        expect(captured.queryParameters['since'], lastSync);
      });

      test('does not update last_product_sync if request fails', () async {
        when(() => httpClient.get(any()))
            .thenAnswer((_) async => http.Response('Error', 500));

        await syncService.pullProducts();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('last_product_sync'), isNull);
      });
    });
  });
}
