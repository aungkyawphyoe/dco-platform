import 'dart:convert';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/sync/change_applier.dart';
import 'package:dco_mobile/core/sync/outbox_writer.dart';
import 'package:dco_mobile/core/sync/sync_api.dart';
import 'package:dco_mobile/core/sync/sync_engine.dart';
import 'package:dco_mobile/features/trips/trip_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/sync/sync_engine_test.dart' show FakeMediaApi, FakeSyncApi;

void main() {
  test(
    'restores a local active trip and pushes only its completed snapshot',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final now = DateTime.now().toUtc();
      await db
          .into(db.vehicleRecords)
          .insert(
            VehicleRecordsCompanion.insert(
              id: 'vehicle',
              userId: 'owner',
              name: 'Car',
              make: 'Honda',
              model: 'Fit',
              year: 2019,
              licensePlate: 'CAR',
              fuelType: 'petrol',
              mileage: 62,
              createdAt: now,
              updatedAt: now,
            ),
          );
      final api = FakeSyncApi();
      final outbox = OutboxWriter(db);
      final sync = SyncEngine(
        db: db,
        api: api,
        mediaApi: FakeMediaApi(),
        currentUser: () => 'owner',
        autoSyncEnabled: () => false,
      );
      addTearDown(() async {
        sync.dispose();
        await db.close();
      });
      TripRepository open(String user) => TripRepository(
        db: db,
        outbox: outbox,
        sync: sync,
        user: user,
        fleet: false,
      );

      final departure = DateTime.utc(now.year, now.month, now.day, now.hour)
          .subtract(const Duration(hours: 2));
      final arrival = departure.add(const Duration(minutes: 45));
      await open('owner').start(
        vehicle: 'vehicle',
        destination: 'Office',
        origin: 'Home',
        driverLabel: 'Aye',
        note: 'Collect parts',
        purpose: 'business',
        billable: null,
        reading: 100,
        startedAt: departure,
      );
      expect(await db.select(db.outboxEntries).get(), isEmpty);
      expect(await open('another').watch().first, isEmpty);
      final trip = (await open('owner').watch().first).single;
      expect(trip.endedAt, isNull);
      expect(trip.startedAt.toUtc(), departure);
      await expectLater(open('owner').finish(trip, 99), throwsStateError);
      await expectLater(
        open('owner').finish(trip, 108, endedAt: departure),
        throwsStateError,
      );
      await open('owner').finish(
        trip,
        108,
        endedAt: arrival,
        destination: 'Branch office',
      );

      final operation = (await db.select(db.outboxEntries).get()).single;
      expect(operation.entityType, 'trip');
      final body = jsonDecode(operation.payload) as Map<String, dynamic>;
      expect(body, containsPair('origin', 'Home'));
      expect(body, containsPair('driver_label', 'Aye'));
      expect(body, containsPair('note', 'Collect parts'));
      expect(body, containsPair('end_odometer', 108));
      expect(body, containsPair('destination', 'Branch office'));
      expect(body, containsPair('ended_at', arrival.toIso8601String()));
      expect((await open('owner').watch().first).single.syncStatus, 'pending');

      await sync.syncNow(force: true);
      expect(api.recordedOps.single.entityId, trip.id);
      expect(await db.select(db.outboxEntries).get(), isEmpty);

      await ChangeApplier(db).apply(
        SyncChange(
          entityType: 'trip',
          entityId: trip.id,
          op: SyncChangeOp.upsert,
          serverTs: now,
          payload: {...body, 'created_by': 'owner'},
        ),
        userId: 'owner',
      );
      final synced = (await open('owner').watch().first).single;
      expect(synced.syncStatus, 'synced');
      await open('owner').amend(synced, {'destination': 'Head office'});
      final correction = (await db.select(db.outboxEntries).get()).single;
      expect(
        jsonDecode(correction.payload),
        allOf(
          containsPair('destination', 'Head office'),
          containsPair('revision', 1),
          contains('operation_id'),
        ),
      );
      expect((await open('owner').watch().first).single.destination, 'Branch office');
    },
  );
}
