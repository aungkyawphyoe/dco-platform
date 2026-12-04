import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/providers.dart';
import '../../core/sync/outbox_models.dart';
import '../../core/sync/outbox_writer.dart';
import '../../core/sync/sync_engine.dart';

final tripRepositoryProvider = Provider<TripRepository?>((ref) {
  final user = ref.watch(currentUserIdProvider);
  if (user == null) return null;
  return TripRepository(
    db: ref.watch(recordDatabaseProvider),
    outbox: ref.watch(outboxWriterProvider),
    sync: ref.watch(syncEngineProvider),
    user: user,
    fleet: ref.watch(driverOrganizationIdProvider) != null,
  );
});

final tripLogProvider = StreamProvider<List<TripRecord>>((ref) {
  return ref.watch(tripRepositoryProvider)?.watch() ?? Stream.value([]);
});

class TripRepository {
  TripRepository({
    required this.db,
    required this.outbox,
    required this.sync,
    required this.user,
    required this.fleet,
  });

  final AppDatabase db;
  final OutboxWriter outbox;
  final SyncEngine sync;
  final String user;
  final bool fleet;

  Stream<List<TripRecord>> watch() =>
      (db.select(db.tripRecords)
            ..where((row) => row.userId.equals(user))
            ..orderBy([(row) => OrderingTerm.desc(row.startedAt)]))
          .watch();

  Future<void> _requireVehicle(String id) async {
    final row =
        await (db.select(db.vehicleRecords)..where(
              (vehicle) =>
                  vehicle.id.equals(id) & vehicle.archived.equals(false),
            ))
            .getSingleOrNull();
    if (row == null ||
        (!fleet && (row.userId != user || row.source != 'owned'))) {
      throw StateError('Vehicle is unavailable');
    }
  }

  Future<void> start({
    required String vehicle,
    required String destination,
    required String purpose,
    required bool? billable,
    required double reading,
  }) => db.transaction(() async {
    await _requireVehicle(vehicle);
    final active =
        await (db.select(db.tripRecords)
              ..where((row) => row.userId.equals(user) & row.endedAt.isNull()))
            .getSingleOrNull();
    if (active != null) throw StateError('Trip already active');
    await db
        .into(db.tripRecords)
        .insert(
          TripRecordsCompanion.insert(
            id: const Uuid().v4(),
            userId: user,
            vehicleId: vehicle,
            destination: destination,
            purpose: purpose,
            billable: Value(billable),
            startedAt: DateTime.now().toUtc(),
            startOdometer: reading,
            odometerUnit: 'km',
            syncStatus: 'active',
          ),
        );
  });

  Future<void> finish(TripRecord snapshot, double reading) async {
    await db.transaction(() async {
      await _requireVehicle(snapshot.vehicleId);
      final active =
          await (db.select(db.tripRecords)..where(
                (row) =>
                    row.id.equals(snapshot.id) &
                    row.userId.equals(user) &
                    row.endedAt.isNull(),
              ))
              .getSingleOrNull();
      if (active == null || reading < active.startOdometer) {
        throw StateError('Trip or reading changed');
      }
      final now = DateTime.now().toUtc();
      if (!now.isAfter(active.startedAt)) {
        throw StateError('Trip end precedes start');
      }
      await (db.update(
        db.tripRecords,
      )..where((row) => row.id.equals(active.id))).write(
        TripRecordsCompanion(
          endedAt: Value(now),
          endOdometer: Value(reading),
          syncStatus: const Value('pending'),
        ),
      );
      await _queue(active, now, reading);
    });
    unawaited(sync.syncNow());
  }

  Future<void> logPast({
    required String vehicle,
    required String destination,
    required String purpose,
    required bool? billable,
    required DateTime startedAt,
    required DateTime endedAt,
    required double startReading,
    required double endReading,
  }) async {
    await db.transaction(() async {
      await _requireVehicle(vehicle);
      if (!endedAt.isAfter(startedAt) || endReading < startReading) {
        throw StateError('Invalid trip readings');
      }
      final row = TripRecord(
        id: const Uuid().v4(),
        userId: user,
        vehicleId: vehicle,
        destination: destination,
        purpose: purpose,
        billable: billable,
        startedAt: startedAt,
        endedAt: endedAt,
        startOdometer: startReading,
        endOdometer: endReading,
        odometerUnit: 'km',
        syncStatus: 'pending',
      );
      await db.into(db.tripRecords).insert(row);
      await _queue(row, endedAt, endReading);
    });
    unawaited(sync.syncNow());
  }

  Future<void> _queue(TripRecord row, DateTime endedAt, double reading) =>
      outbox.enqueue(
        userId: user,
        entityType: OutboxEntityType.trip,
        entityId: row.id,
        op: OutboxOp.upsert,
        payload: {
          'vehicle_id': row.vehicleId,
          'destination': row.destination,
          'purpose': row.purpose,
          'billable': row.billable,
          'started_at': row.startedAt.toUtc().toIso8601String(),
          'ended_at': endedAt.toUtc().toIso8601String(),
          'start_odometer': row.startOdometer,
          'end_odometer': reading,
          'odometer_unit': row.odometerUnit,
        },
      );

  Future<void> discard(String id) => db.transaction(() async {
    final removed =
        await (db.delete(db.tripRecords)..where(
              (row) =>
                  row.id.equals(id) &
                  row.userId.equals(user) &
                  row.syncStatus.isIn(['active', 'rejected']),
            ))
            .go();
    if (removed == 0) return;
    await (db.delete(db.outboxEntries)..where(
          (row) =>
              row.userId.equals(user) &
              row.entityId.equals(id) &
              row.entityType.equals(OutboxEntityType.trip) &
              row.parked.equals(true),
        ))
        .go();
  });
}
