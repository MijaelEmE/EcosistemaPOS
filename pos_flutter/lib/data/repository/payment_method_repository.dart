import 'package:drift/drift.dart';
import '../local/db.dart';
import '../../logic/models/payment_method.dart' as model;

class PaymentMethodRepository {
  final AppDatabase db;

  PaymentMethodRepository(this.db);

  Stream<List<PaymentMethodEntry>> watchPaymentMethods() {
    return db.select(db.paymentMethods).watch();
  }

  Future<List<PaymentMethodEntry>> getAllPaymentMethods() async {
    return await db.select(db.paymentMethods).get();
  }

  Future<void> upsertPaymentMethods(List<model.PaymentMethod> methods) async {
    await db.batch((batch) {
      for (final m in methods) {
        batch.insert(
          db.paymentMethods,
          PaymentMethodsCompanion.insert(
            id: m.id,
            name: m.name,
            icon: Value(m.icon),
            isDefault: Value(m.isDefault),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  // To map from DB entry to logic model
  model.PaymentMethod toModel(PaymentMethodEntry entry) {
    return model.PaymentMethod(
      id: entry.id,
      name: entry.name,
      icon: entry.icon,
      isDefault: entry.isDefault,
    );
  }
}
