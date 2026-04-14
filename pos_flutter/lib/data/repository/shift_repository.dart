import 'package:drift/drift.dart';
import '../local/db.dart';
import 'package:uuid/uuid.dart';

class ShiftRepository {
  final AppDatabase db;
  final _uuid = const Uuid();

  ShiftRepository(this.db);

  Future<Shift?> getCurrentShift() async {
    return (db.select(db.shifts)..where((t) => t.status.equals('OPEN')))
        .getSingleOrNull();
  }

  Future<void> startShift(int initialBalanceCents) async {
    final shiftId = _uuid.v4();
    final startTime = DateTime.now();

    await db.transaction(() async {
      // 1. Insert into shifts table
      await db.into(db.shifts).insert(ShiftsCompanion.insert(
            id: shiftId,
            userId:
                'default-user', // Hardcoded for now until Auth is implemented
            startTime: startTime,
            initialBalanceCents: initialBalanceCents,
            status: 'OPEN',
          ));

      // 2. Insert Event for sync
      await db.into(db.localEvents).insert(LocalEventsCompanion.insert(
            eventId: _uuid.v4(),
            streamId: shiftId,
            version: 1,
            type: 'ShiftStarted',
            payload: '{"initial_balance": $initialBalanceCents}',
          ));
    });
  }

  Future<void> endShift(String shiftId, int finalBalanceCents) async {
    final endTime = DateTime.now();

    await db.transaction(() async {
      // 1. Update shifts table
      await (db.update(db.shifts)..where((t) => t.id.equals(shiftId))).write(
        ShiftsCompanion(
          endTime: Value(endTime),
          finalBalanceCents: Value(finalBalanceCents),
          status: const Value('CLOSED'),
        ),
      );

      // 2. Insert Event for sync
      await db.into(db.localEvents).insert(LocalEventsCompanion.insert(
            eventId: _uuid.v4(),
            streamId: shiftId,
            version: 2,
            type: 'ShiftEnded',
            payload: '{"final_balance": $finalBalanceCents}',
          ));
    });
  }
}
