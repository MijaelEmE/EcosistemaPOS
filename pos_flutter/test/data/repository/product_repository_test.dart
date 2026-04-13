import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';

void main() {
  late AppDatabase db;
  late ProductRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = ProductRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('ProductRepository.upsertProducts', () {
    test('inserts new products and updates existing ones', () async {
      final p1 = Product(
        id: '1',
        sku: 'SKU-1',
        name: 'Product 1',
        priceCents: 100,
        category: 'Cat 1',
        stockQuantity: 10,
      );

      final p2 = Product(
        id: '2',
        sku: 'SKU-2',
        name: 'Product 2',
        priceCents: 200,
        category: 'Cat 2',
        stockQuantity: 20,
      );

      // 1. Initial upsert
      await repository.upsertProducts([p1, p2]);

      var products = await db.select(db.products).get();
      expect(products.length, 2);
      expect(products.any((p) => p.sku == 'SKU-1'), true);
      expect(products.any((p) => p.sku == 'SKU-2'), true);

      // 2. Update p1 and add p3
      final p1Updated = p1.copyWith(name: 'Product 1 Updated', priceCents: 150);
      final p3 = Product(
        id: '3',
        sku: 'SKU-3',
        name: 'Product 3',
        priceCents: 300,
        category: 'Cat 3',
        stockQuantity: 30,
      );

      await repository.upsertProducts([p1Updated, p3]);

      products = await db.select(db.products).get();
      expect(products.length, 3);

      final savedP1 = products.firstWhere((p) => p.id == '1');
      expect(savedP1.name, 'Product 1 Updated');
      expect(savedP1.priceCents, 150);

      expect(products.any((p) => p.id == '3'), true);
    });
  });
}
