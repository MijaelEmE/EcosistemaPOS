import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'db.g.dart';

class LocalEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get eventId => text()(); // UUID
  TextColumn get streamId => text()();
  IntColumn get version => integer()();
  TextColumn get type => text()();
  TextColumn get payload => text()(); // JSON string
  TextColumn get metadata => text().nullable()(); // JSON string
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Products extends Table {
  TextColumn get id => text()();
  TextColumn get sku => text()();
  TextColumn get name => text()();
  IntColumn get priceCents => integer()();
  TextColumn get category => text()();
  IntColumn get stockQuantity => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class Shifts extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime().nullable()();
  IntColumn get initialBalanceCents => integer()();
  IntColumn get finalBalanceCents => integer().nullable()();
  TextColumn get status => text()(); // OPEN, CLOSED

  @override
  Set<Column> get primaryKey => {id};
}

class Sales extends Table {
  TextColumn get id => text()();
  TextColumn get shiftId => text()();
  TextColumn get customerId => text().nullable()();
  IntColumn get totalCents => integer()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get payments => text()(); // JSON list of payments

  @override
  Set<Column> get primaryKey => {id};
}

class SaleItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get saleId => text()();
  TextColumn get productId => text()();
  TextColumn get productName => text()();
  IntColumn get quantity => integer()();
  IntColumn get priceCents => integer()();
}

@DataClassName('PaymentMethodEntry')
class PaymentMethods extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get icon => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
    tables: [LocalEvents, Products, Shifts, Sales, SaleItems, PaymentMethods])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await m.addColumn(products, products.category);
        }
        if (from < 3) {
          await m.createTable(shifts);
          await m.createTable(sales);
          await m.createTable(saleItems);
        }
        if (from < 4) {
          await m.createTable(paymentMethods);
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}
