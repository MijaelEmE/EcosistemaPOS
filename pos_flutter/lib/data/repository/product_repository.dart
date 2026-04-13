import 'package:drift/drift.dart';
import '../local/db.dart';

class ProductRepository {
  final AppDatabase db;

  ProductRepository(this.db);

  Stream<List<Product>> watchProducts() {
    return db.select(db.products).watch();
  }

  Stream<List<Product>> searchProducts(String query) {
    if (query.isEmpty) {
      return watchProducts();
    }
    return (db.select(db.products)
          ..where((t) => t.name.contains(query) | t.sku.contains(query)))
        .watch();
  }

  Future<Product?> getProductById(String id) {
    return (db.select(db.products)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsertProducts(List<Product> products) async {
    await db.batch((batch) {
      batch.insertAll(
        db.products,
        products,
        mode: InsertMode.insertOrReplace,
      );
    });
  }
}
