import 'package:drift/drift.dart';
import '../local/db.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../logic/models/cart_item.dart';
import '../../logic/models/payment.dart';

class SaleRepository {
  final AppDatabase db;
  final _uuid = const Uuid();

  SaleRepository(this.db);

  Future<String> createSale({
    required String streamId,
    required List<CartItem> items,
    required List<Payment> payments,
    required String shiftId,
    String? customerId,
  }) async {
    final payload = jsonEncode({
      'items': items.map((e) => e.toJson()).toList(),
      'payments': payments.map((e) => e.toJson()).toList(),
      'shiftId': shiftId,
      'customerId': customerId,
    });

    final saleId = _uuid.v4();

    // Calculate total including 10% tax
    final grossSubtotalCents =
        items.fold(0, (sum, item) => sum + item.grossSubtotalCents);
    final totalDiscountCents =
        items.fold(0, (sum, item) => sum + item.discountCents);
    final taxCents = (grossSubtotalCents * 0.10).round();
    final totalCents = grossSubtotalCents + taxCents - totalDiscountCents;

    await db.transaction(() async {
      // 1. Insert Local Event
      await db.into(db.localEvents).insert(LocalEventsCompanion.insert(
            eventId: _uuid.v4(),
            streamId: streamId,
            version: 1, // Initial version for a new sale stream
            type: 'SaleCreated',
            payload: payload,
          ));

      // 2. Project into Sales table for history
      await db.into(db.sales).insert(SalesCompanion.insert(
            id: saleId,
            shiftId: shiftId,
            customerId: Value(customerId),
            totalCents: totalCents,
            createdAt: DateTime.now(),
            payments: jsonEncode(payments.map((e) => e.toJson()).toList()),
          ));

      // 3. Project into SaleItems table
      for (final item in items) {
        await db.into(db.saleItems).insert(SaleItemsCompanion.insert(
              saleId: saleId,
              productId: item.productId,
              productName: item.name,
              quantity: item.quantity,
              priceCents: item.priceCents,
            ));

        // 4. Update local projection (decrement stock)
        final productId = item.productId;
        final quantity = item.quantity;

        final product = await (db.select(db.products)
              ..where((t) => t.id.equals(productId)))
            .getSingleOrNull();
        if (product != null) {
          await (db.update(db.products)..where((t) => t.id.equals(productId)))
              .write(
            ProductsCompanion(
              stockQuantity: Value(product.stockQuantity - quantity),
            ),
          );
        }
      }
    });

    return saleId;
  }

  Future<List<LocalEvent>> getUnsyncedEvents() {
    return (db.select(db.localEvents)..where((t) => t.isSynced.equals(false)))
        .get();
  }

  Future<void> markAsSynced(int id) {
    return (db.update(db.localEvents)..where((t) => t.id.equals(id))).write(
      const LocalEventsCompanion(isSynced: Value(true)),
    );
  }

  Stream<List<Sale>> watchSales({String? query}) {
    final select = db.select(db.sales);
    if (query != null && query.isNotEmpty) {
      select
          .where((t) => t.id.like('%$query%') | t.customerId.like('%$query%'));
    }
    return (select..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  }

  Future<List<SaleItem>> getSaleItems(String saleId) {
    return (db.select(db.saleItems)..where((t) => t.saleId.equals(saleId)))
        .get();
  }

  Future<Sale?> getSaleById(String saleId) {
    return (db.select(db.sales)..where((t) => t.id.equals(saleId)))
        .getSingleOrNull();
  }
}
