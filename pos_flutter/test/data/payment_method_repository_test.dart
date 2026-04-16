import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/data/repository/payment_method_repository.dart';
import 'package:pos_flutter/logic/models/payment_method.dart' as model;

void main() {
  late AppDatabase database;
  late PaymentMethodRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = PaymentMethodRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  group('PaymentMethodRepository', () {
    test('upsert and get all should work', () async {
      final methods = [
        const model.PaymentMethod(
            id: 'pm-1', name: 'Method 1', isDefault: true),
        const model.PaymentMethod(id: 'pm-2', name: 'Method 2', icon: 'icon2'),
      ];

      await repository.upsertPaymentMethods(methods);

      final result = await repository.getAllPaymentMethods();

      expect(result.length, 2);
      expect(result.any((e) => e.id == 'pm-1' && e.isDefault == true), isTrue);
      expect(result.any((e) => e.id == 'pm-2' && e.icon == 'icon2'), isTrue);
    });

    test('watchPaymentMethods should emit updates', () async {
      // Use a more robust check for streams in drift
      final stream = repository.watchPaymentMethods();

      // Get initial state
      final initial = await stream.first;
      expect(initial, isEmpty);

      // Trigger update
      await repository.upsertPaymentMethods([
        const model.PaymentMethod(id: 'pm-1', name: 'Method 1'),
      ]);

      // Get next state
      final updated = await stream.skip(1).first;
      expect(updated, hasLength(1));
    });

    test('toModel should correctly map DB entry to logic model', () {
      final entry = PaymentMethodEntry(
        id: 'pm-1',
        name: 'Method 1',
        icon: 'icon1',
        isDefault: true,
      );

      final m = repository.toModel(entry);

      expect(m.id, 'pm-1');
      expect(m.name, 'Method 1');
      expect(m.icon, 'icon1');
      expect(m.isDefault, true);
    });
  });
}
