import 'package:flutter_test/flutter_test.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/repository/payment_method_repository.dart';
import 'package:pos_flutter/data/sync/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';
import 'dart:io';

void main() {
  test('End-to-end sync verification', () async {
    final productId = Platform.environment['VERIFY_PRODUCT_ID'];
    final expectedCategory = Platform.environment['VERIFY_EXPECTED_CATEGORY'];
    final baseUrl = Platform.environment['API_URL'] ?? 'http://localhost:8080';

    if (productId == null) {
      fail('VERIFY_PRODUCT_ID environment variable is not set');
    }

    print('Verifying product: $productId');
    print('Expected category: $expectedCategory');
    print('Base URL: $baseUrl');

    final db = AppDatabase(NativeDatabase.memory());
    final productRepo = ProductRepository(db);
    final saleRepo = SaleRepository(db);
    final paymentMethodRepo = PaymentMethodRepository(db);

    SharedPreferences.setMockInitialValues({});

    final syncService = SyncService(
      saleRepo,
      productRepo,
      paymentMethodRepo,
      baseUrl: baseUrl,
    );

    print('Running pullProducts...');
    await syncService.pullProducts();

    print('Checking local DB for product...');
    final product = await productRepo.getProductById(productId);

    if (product == null) {
      fail('Product $productId not found in local DB after sync');
    }

    print('✅ Product found: ${product.name}');
    print('✅ SKU: ${product.sku}');
    print('✅ Price: ${product.priceCents}');
    print('✅ Category: ${product.category}');
    print('✅ Stock: ${product.stockQuantity}');

    if (expectedCategory != null && product.category != expectedCategory) {
      fail('Expected category $expectedCategory, but got ${product.category}');
    }

    await db.close();
  });
}
