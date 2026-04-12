import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../repository/sale_repository.dart';

class SyncService {
  final SaleRepository repository;
  final String baseUrl;
  final http.Client _client;

  SyncService(this.repository, {required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  void startSync() {
    // Polling cada 30 segundos
    Timer.periodic(const Duration(seconds: 30), (timer) {
      syncPendingEvents();
    });
    // Primera ejecución inmediata
    syncPendingEvents();
  }

  Future<void> syncPendingEvents() async {
    final unsynced = await repository.getUnsyncedEvents();
    if (unsynced.isEmpty) return;

    // Backend PushHandler expects a slice of envelopes
    final List<Map<String, dynamic>> envelopes = unsynced
        .map((e) => {
              'id': e.eventId,
              'stream_id': e.streamId,
              'version': e.version,
              'type': e.type,
              'payload': jsonDecode(e.payload),
              'metadata': e.metadata != null ? jsonDecode(e.metadata!) : null,
              'created_at': e.createdAt.toIso8601String(),
            })
        .toList();

    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/api/v1/sync/push'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(envelopes),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Success! Mark all as synced
        for (final event in unsynced) {
          await repository.markAsSynced(event.id);
        }
      } else {
        print(
            'Failed to sync events: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error syncing events: $e');
    }
  }
}
