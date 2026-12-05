import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/providers.dart';
import '../../core/sync/outbox_models.dart';
import '../../core/sync/outbox_writer.dart';
import '../../core/sync/sync_engine.dart';
import '../fleet_routes/route_workspace.dart';
import 'trip_gps.dart';

final tripGpsRecorderProvider = Provider<TripGpsRecorder?>((ref) {
  final user = ref.watch(currentUserIdProvider);
  if (user == null) return null;
  final recorder = TripGpsRecorder(ref.watch(recordDatabaseProvider), user);
  ref.onDispose(recorder.dispose);
  return recorder;
});

final tripRepositoryProvider = Provider<TripRepository?>((ref) {
  final user = ref.watch(currentUserIdProvider);
  if (user == null) return null;
  return TripRepository(
    db: ref.watch(recordDatabaseProvider),
    outbox: ref.watch(outboxWriterProvider),
    sync: ref.watch(syncEngineProvider),
    user: user,
    gps: ref.watch(tripGpsRecorderProvider),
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
    this.gps,
  });

  final AppDatabase db;
  final OutboxWriter outbox;
  final SyncEngine sync;
  final String user;
  final bool fleet;
  final TripGpsRecorder? gps;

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

  Future<String> start({
    required String vehicle,
    String? origin,
    String? driverLabel,
    String? note,
    required String destination,
    required String purpose,
    required bool? billable,
    required double reading,
    RouteRun? route,
    DateTime? startedAt,
  }) => db.transaction(() async {
    await _requireVehicle(vehicle);
    if (startedAt != null && startedAt.isAfter(DateTime.now())) {
      throw StateError('Trip start is in the future');
    }
    final active =
        await (db.select(db.tripRecords)
              ..where((row) => row.userId.equals(user) & row.endedAt.isNull()))
            .getSingleOrNull();
    if (active != null) throw StateError('Trip already active');
    if (route != null && (!fleet || route['vehicle_id'] != vehicle)) {
      throw StateError('Route is assigned to a different vehicle');
    }
    final id = const Uuid().v4();
    if (route != null && route['leg_started'] != true) {
      final event = routeEvent(route, {'kind': 'start'});
      await outbox.enqueue(
        userId: user,
        entityType: OutboxEntityType.routeEvent,
        entityId: event['id'] as String,
        op: OutboxOp.upsert,
        payload: event,
      );
    }
    await db
        .into(db.tripRecords)
        .insert(
          TripRecordsCompanion.insert(
            id: id,
            userId: user,
            vehicleId: vehicle,
            origin: Value(origin),
            driverLabel: Value(driverLabel),
            note: Value(note),
            destination: destination,
            purpose: purpose,
            billable: Value(billable),
            startedAt: (startedAt ?? DateTime.now()).toUtc(),
            startOdometer: reading,
            odometerUnit: 'km',
            routeRunId: Value(route?['id'] as String?),
            routeRunRevision: Value(route?['revision'] as int?),
            syncStatus: 'active',
          ),
        );
    if (route != null) sync.requestSync();
    return id;
  });

  Future<void> finish(
    TripRecord snapshot,
    double reading, {
    DateTime? endedAt,
    String? note,
    String? destination,
  }) async {
    if (endedAt != null &&
        (!endedAt.isAfter(snapshot.startedAt) ||
            endedAt.isAfter(DateTime.now()))) {
      throw StateError('Invalid trip arrival time');
    }
    final wasRecording = gps?.recording(snapshot.id) == true;
    if (wasRecording) await gps?.stop();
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
      final arrival = endedAt?.toUtc() ?? now;
      if (!arrival.isAfter(active.startedAt) || arrival.isAfter(now)) {
        throw StateError('Trip end precedes start');
      }
      await (db.update(
        db.tripRecords,
      )..where((row) => row.id.equals(active.id))).write(
        TripRecordsCompanion(
          note: Value(note ?? active.note),
          destination: Value(destination ?? active.destination),
          endedAt: Value(arrival),
          endOdometer: Value(reading),
          syncStatus: const Value('pending'),
        ),
      );
      await _queue(
        active.copyWith(
          note: Value(note ?? active.note),
          destination: destination ?? active.destination,
        ),
        arrival,
        reading,
      );
      final job = await (db.select(
        db.tripGpsJobs,
      )..where((row) => row.tripId.equals(active.id))).getSingleOrNull();
      if (job != null) {
        await (db.update(
          db.tripGpsJobs,
        )..where((row) => row.tripId.equals(active.id))).write(
          TripGpsJobsCompanion(
            state: const Value('ready'),
            interrupted: Value(job.interrupted || !wasRecording),
          ),
        );
      }
    });
    unawaited(sync.syncNow());
  }

  Future<void> logPast({
    required String vehicle,
    String? origin,
    String? driverLabel,
    String? note,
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
        origin: origin,
        driverLabel: driverLabel,
        note: note,
        destination: destination,
        purpose: purpose,
        billable: billable,
        startedAt: startedAt,
        endedAt: endedAt,
        startOdometer: startReading,
        endOdometer: endReading,
        odometerUnit: 'km',
        revision: 1,
        expenseLinks: '[]',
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
          'origin': row.origin,
          'driver_label': row.driverLabel,
          'note': row.note,
          'destination': row.destination,
          'purpose': row.purpose,
          'billable': row.billable,
          'started_at': row.startedAt.toUtc().toIso8601String(),
          'ended_at': endedAt.toUtc().toIso8601String(),
          'start_odometer': row.startOdometer,
          'end_odometer': reading,
          'odometer_unit': row.odometerUnit,
          if (row.routeRunId != null) 'route_run_id': row.routeRunId,
          if (row.routeRunRevision != null)
            'route_run_revision': row.routeRunRevision,
          'expense_links': [
            for (final link in tripLinks(row))
              {'kind': link['kind'], 'source_id': link['source_id']},
          ],
        },
      );

  Future<TripRecord?> read(String id) =>
      (db.select(db.tripRecords)
            ..where((row) => row.id.equals(id) & row.userId.equals(user)))
          .getSingleOrNull();

  Future<void> amend(TripRecord trip, Map<String, dynamic> change) async {
    await db.transaction(() async {
      final current = await read(trip.id);
      if (current?.syncStatus != 'synced' ||
          current?.revision != trip.revision ||
          current?.voidedAt != null) {
        throw StateError('Refresh trip before editing');
      }
      await _requireVehicle(trip.vehicleId);
      await outbox.enqueue(
        userId: user,
        entityType: OutboxEntityType.trip,
        entityId: trip.id,
        op: OutboxOp.upsert,
        payload: {
          'vehicle_id': trip.vehicleId,
          'revision': trip.revision,
          'operation_id': const Uuid().v4(),
          ...change,
        },
      );
      await (db.update(db.tripRecords)..where((row) => row.id.equals(trip.id)))
          .write(const TripRecordsCompanion(syncStatus: Value('pending')));
    });
    sync.requestSync();
  }

  Future<void> updateLinks(
    String id,
    List<Map<String, dynamic>> selected,
  ) async {
    final trip = await read(id);
    if (trip == null || trip.voidedAt != null) {
      throw StateError('Trip unavailable');
    }
    if (trip.syncStatus == 'active') {
      final changed =
          await (db.update(db.tripRecords)..where(
                (row) =>
                    row.id.equals(id) &
                    row.userId.equals(user) &
                    row.syncStatus.equals('active'),
              ))
              .write(
                TripRecordsCompanion(expenseLinks: Value(jsonEncode(selected))),
              );
      if (changed == 0) throw StateError('Trip changed');
      return;
    }
    await amend(trip, {
      'expense_links': [
        for (final link in selected)
          {'kind': link['kind'], 'source_id': link['source_id']},
      ],
    });
  }

  Future<void> linkCreated(String id, String kind, String source) async {
    final trip = await read(id);
    if (trip == null) throw StateError('Trip unavailable');
    final links = tripLinks(trip)
        .where((link) => link['source_id'] != source || link['kind'] != kind)
        .toList();
    await updateLinks(id, [
      ...links,
      {'kind': kind, 'source_id': source},
    ]);
  }

  Future<void> removeTrack(String id) async {
    final trip = await read(id);
    if (trip == null || trip.endedAt == null) {
      throw StateError('Trip unavailable');
    }
    await db.transaction(() async {
      await (db.delete(
        db.tripGpsPoints,
      )..where((row) => row.tripId.equals(id))).go();
      await db
          .into(db.tripGpsJobs)
          .insertOnConflictUpdate(
            TripGpsJobsCompanion.insert(
              tripId: id,
              userId: user,
              state: 'remove',
              createdAt: DateTime.now(),
            ),
          );
    });
    sync.requestSync();
  }

  Future<void> discard(String id) async {
    if (gps?.recording(id) == true) await gps?.stop();
    await db.transaction(() async {
      final trip = await read(id);
      if (trip == null || !['active', 'rejected'].contains(trip.syncStatus)) {
        return;
      }
      final pending =
          await (db.select(db.outboxEntries)..where(
                (row) =>
                    row.userId.equals(user) &
                    row.entityId.equals(id) &
                    row.entityType.equals(OutboxEntityType.trip) &
                    row.parked.equals(true),
              ))
              .get();
      final correction = pending.any(
        (row) => (jsonDecode(row.payload) as Map)['operation_id'] != null,
      );
      if (correction) {
        await (db.update(db.tripRecords)..where((row) => row.id.equals(id)))
            .write(const TripRecordsCompanion(syncStatus: Value('synced')));
      } else {
        await (db.delete(
          db.tripRecords,
        )..where((row) => row.id.equals(id))).go();
        await (db.delete(
          db.tripGpsPoints,
        )..where((row) => row.tripId.equals(id))).go();
        await (db.delete(
          db.tripGpsJobs,
        )..where((row) => row.tripId.equals(id))).go();
      }
      for (final row in pending) {
        await (db.delete(
          db.outboxEntries,
        )..where((item) => item.id.equals(row.id))).go();
      }
    });
  }
}

List<Map<String, dynamic>> tripLinks(TripRecord trip) =>
    (jsonDecode(trip.expenseLinks) as List).cast<Map<String, dynamic>>();
