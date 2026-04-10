import 'package:drift/drift.dart';
import '../local/db.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';

class SaleRepository {
  final AppDatabase db;
  final _uuid = const Uuid();

  SaleRepository(this.db);

  Stream<List<Product>> watchProducts() {
    return db.select(db.products).watch();
  }

  Future<void> createSale(String streamId, List<Map<String, dynamic>> items) async {
    final payload = jsonEncode({'items': items});
    
    await db.transaction(() async {
      // 1. Insert Local Event
      await db.into(db.localEvents).insert(LocalEventsCompanion.insert(
        eventId: _uuid.v4(),
        streamId: streamId,
        version: 1, // Initial version for a new sale stream
        type: 'SaleCreated',
        payload: payload,
      ));

      // 2. Update local projection (decrement stock)
      for (final item in items) {
        final productId = item['product_id'] as String;
        final quantity = item['quantity'] as int;

        final product = await (db.select(db.products)..where((t) => t.id.equals(productId))).getSingleOrNull();
        if (product != null) {
          await (db.update(db.products)..where((t) => t.id.equals(productId))).write(
            ProductsCompanion(
              stockQuantity: Value(product.stockQuantity - quantity),
            ),
          );
        }
      }
    });
  }

  Future<List<LocalEvent>> getUnsyncedEvents() {
    return (db.select(db.localEvents)..where((t) => t.isSynced.equals(false))).get();
  }

  Future<void> markAsSynced(int id) {
    return (db.update(db.localEvents)..where((t) => t.id.equals(id))).write(
      const LocalEventsCompanion(isSynced: Value(true)),
    );
  }
}
