import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../local/db.dart';
import '../repository/product_repository.dart';
import '../repository/sale_repository.dart';
import '../repository/payment_method_repository.dart';
import '../../logic/models/payment_method.dart' as model;

class SyncService {
  final SaleRepository repository;
  final ProductRepository productRepository;
  final PaymentMethodRepository paymentMethodRepository;
  final String baseUrl;
  final http.Client _client;

  SyncService(
      this.repository, this.productRepository, this.paymentMethodRepository,
      {required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  void startSync() {
    // Polling cada 30 segundos
    Timer.periodic(const Duration(seconds: 30), (timer) {
      syncPendingEvents();
      pullProducts();
      pullPaymentMethods();
    });
    // Primera ejecución inmediata
    syncPendingEvents();
    pullProducts();
    pullPaymentMethods();
  }

  Future<void> pullPaymentMethods() async {
    try {
      final url = Uri.parse('$baseUrl/api/v1/payment-methods');
      final response = await _client.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final methods =
              data.map((json) => model.PaymentMethod.fromJson(json)).toList();
          await paymentMethodRepository.upsertPaymentMethods(methods);
        }
      }
    } catch (e) {
      // Error pulling payment methods
    }
  }

  Future<void> pullProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastSync = prefs.getString('last_product_sync');

      final queryParams = <String, String>{};
      if (lastSync != null) {
        queryParams['since'] = lastSync;
      }

      final url = Uri.parse('$baseUrl/api/v1/products').replace(
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );

      final response = await _client.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final products = data.map((json) {
            return Product(
              id: json['id'],
              sku: json['sku'],
              name: json['name'],
              priceCents: json['price_cents'],
              category: json['category'] ?? 'General',
              stockQuantity: json['stock_quantity'],
            );
          }).toList();

          await productRepository.upsertProducts(products);
        }

        // RFC3339 / ISO 8601
        final now = DateTime.now().toUtc().toIso8601String();
        await prefs.setString('last_product_sync', now);
      } else {
        // Failed to pull products
      }
    } catch (e) {
      // Error pulling products
    }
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
        // Failed to sync events
      }
    } catch (e) {
      // Error syncing events
    }
  }
}
