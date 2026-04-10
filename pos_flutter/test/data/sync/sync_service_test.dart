import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/sync/sync_service.dart';
import 'package:pos_flutter/data/local/db.dart';

class MockSaleRepository extends Mock implements SaleRepository {}
class MockHttpClient extends Mock implements http.Client {}

void main() {
  late SaleRepository repository;
  late http.Client httpClient;
  late SyncService syncService;

  setUpAll(() {
    registerFallbackValue(Uri());
  });

  setUp(() {
    repository = MockSaleRepository();
    httpClient = MockHttpClient();
    syncService = SyncService(repository, baseUrl: 'http://localhost:8080', client: httpClient);
  });

  group('SyncService', () {
    test('handles 409 Conflict response by not marking events as synced', () async {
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
  });
}
