import 'package:flutter_test/flutter_test.dart';
import 'package:pos_flutter/logic/models/payment_method.dart';

void main() {
  group('PaymentMethod Model', () {
    test('toJson and fromJson should be symmetrical', () {
      const pm = PaymentMethod(
        id: 'test-pm',
        name: 'Test Payment',
        icon: 'test_icon',
        isDefault: true,
      );

      final json = pm.toJson();
      final fromJson = PaymentMethod.fromJson(json);

      expect(fromJson.id, pm.id);
      expect(fromJson.name, pm.name);
      expect(fromJson.icon, pm.icon);
      expect(fromJson.isDefault, pm.isDefault);
    });

    test('byName should return correct method or default to cash', () {
      expect(PaymentMethod.byName('card'), PaymentMethod.card);
      expect(PaymentMethod.byName('non-existent'), PaymentMethod.cash);
    });

    test('equality should be based on ID', () {
      const pm1 = PaymentMethod(id: '1', name: 'A');
      const pm2 = PaymentMethod(id: '1', name: 'B');
      const pm3 = PaymentMethod(id: '2', name: 'A');

      expect(pm1, pm2);
      expect(pm1, isNot(pm3));
    });
  });
}
