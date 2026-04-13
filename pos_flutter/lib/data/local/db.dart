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

@DriftDatabase(tables: [LocalEvents, Products])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await m.addColumn(products, products.category);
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
