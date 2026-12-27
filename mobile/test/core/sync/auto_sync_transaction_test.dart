import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/sync/outbox_models.dart';
import 'package:dco_mobile/core/sync/outbox_writer.dart';
import 'package:dco_mobile/core/sync/sync_engine.dart';
import 'package:dco_mobile/features/documents/data/repositories/document_repository_impl.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:dco_mobile/features/fuel/data/repositories/fuel_repository_impl.dart';
import 'package:dco_mobile/features/fuel/domain/entities/fuel_catalog_type.dart';
import 'package:dco_mobile/features/fuel/domain/entities/fuel_log.dart';
import 'package:dco_mobile/features/garage/data/repositories/vehicle_repository_impl.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/maintenance/data/repositories/maintenance_repository_impl.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/service_record.dart';
import 'package:dco_mobile/features/trips/trip_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sync_engine_test.dart' show FakeMediaApi, FakeSyncApi;

void main() {
  const user = 'owner';
  late AppDatabase db;
  late OutboxWriter outbox;
  late SyncEngine sync;
  late FakeSyncApi api;
  late ExpenseRepositoryImpl expenses;
  late bool enabled;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    outbox = OutboxWriter(db);
    api = FakeSyncApi();
    enabled = true;
    sync = SyncEngine(
      db: db,
      api: api,
      mediaApi: FakeMediaApi(),
      currentUser: () => user,
      autoSyncEnabled: () => enabled,
      outbox: outbox,
      debounce: Duration.zero,
    );
    expenses = ExpenseRepositoryImpl(db: db, outbox: outbox, syncEngine: sync);
  });

  tearDown(() async {
    sync.dispose();
    await db.close();
  });

  Future<Vehicle> seedVehicle({FuelType type = FuelType.petrol}) async {
    final vehicle = await VehicleRepositoryImpl(db: db, outbox: outbox).add(
      userId: user,
      draft: VehicleDraft(
        name: 'Car',
        make: 'Toyota',
        model: 'Camry',
        year: 2022,
        licensePlate: 'ABC123',
        fuelType: type,
        mileage: 10000,
      ),
    );
    await db.delete(db.outboxEntries).go();
    return vehicle;
  }

  Future<void> expectAutoSync(Future<void> Function() save, String type) async {
    final before = api.recordedOps.length;
    final completed = sync.stream
        .skipWhile((state) => state.phase != SyncPhase.syncing)
        .firstWhere((state) => state.phase != SyncPhase.syncing);
    await save();
    final state = await completed.timeout(const Duration(seconds: 3));
    expect(state.phase, SyncPhase.idle, reason: state.errorCode);
    expect(
      api.recordedOps.skip(before).map((op) => op.entityType),
      contains(type),
    );
    expect(await db.select(db.outboxEntries).get(), isEmpty);
  }

  for (final kind in FuelLogKind.values) {
    test('$kind form automatically syncs both create and edit', () async {
      final charging = kind == FuelLogKind.charge;
      final car = await seedVehicle(
        type: charging ? FuelType.electric : FuelType.petrol,
      );
      final fuel = FuelRepositoryImpl(
        db: db,
        outbox: outbox,
        syncEngine: sync,
        expenseRepository: expenses,
      );
      await fuel.ensureDefaultFuelTypes(user);
      final types = await fuel
          .watchFuelTypes(
            user,
            kind: charging ? FuelCatalogKind.electric : FuelCatalogKind.liquid,
          )
          .first;
      FuelLogDraft draft(double cost) => FuelLogDraft(
        loggedOn: DateTime(2026, 8, 20),
        fuelTypeId: types.first.id,
        amount: 40,
        cost: cost,
        fillStatus: charging ? 'unknown' : 'partial',
        batteryLevel: charging ? 85 : null,
        batteryLevelBefore: charging ? 33 : null,
      );
      late FuelLog log;
      await expectAutoSync(
        () => db.transaction(() async {
          log = await fuel.addLog(
            userId: user,
            vehicleId: car.id,
            kind: kind,
            draft: draft(52000),
          );
        }),
        OutboxEntityType.fuelLog,
      );
      await expectAutoSync(
        () => db.transaction(() async {
          await fuel.updateLog(
            userId: user,
            logId: log.id,
            kind: kind,
            draft: draft(51000),
          );
        }),
        OutboxEntityType.fuelLog,
      );
    });
  }

  for (final reading in [false, true]) {
    test(
      '${reading ? "Odometer" : "Service"} form automatically syncs create and edit',
      () async {
        final car = await seedVehicle();
        final repo = MaintenanceRepositoryImpl(
          db: db,
          outbox: outbox,
          syncEngine: sync,
          expenseRepository: expenses,
        );
        ServiceRecordDraft draft(double mileage) => ServiceRecordDraft(
          isReading: reading,
          title: reading ? 'Reading' : 'Car wash',
          servicedOn: DateTime(2026, 12, 7),
          odometer: mileage,
          totalCost: reading ? 0 : 7000,
          items: reading
              ? []
              : [const ServiceLineDraft(name: 'Car wash', lineCost: 7000)],
        );
        late ServiceRecord record;
        await expectAutoSync(
          () => db.transaction(() async {
            record = await repo.registerService(
              userId: user,
              vehicle: car,
              draft: draft(12000),
            );
          }),
          OutboxEntityType.serviceRecord,
        );
        await expectAutoSync(
          () => db.transaction(() async {
            await repo.updateService(
              userId: user,
              vehicle: car,
              serviceRecordId: record.id,
              draft: draft(12001),
            );
          }),
          OutboxEntityType.serviceRecord,
        );
      },
    );
  }

  TripRepository trips({bool fleet = false}) => TripRepository(
    db: db,
    outbox: outbox,
    sync: sync,
    user: user,
    fleet: fleet,
  );

  test(
    'starting a fleet route syncs the start event and leaves the trip active',
    () async {
      final car = await seedVehicle();
      final repo = trips(fleet: true);
      await expectAutoSync(() async {
        await repo.start(
          vehicle: car.id,
          destination: 'Office',
          purpose: 'business',
          billable: null,
          reading: 100,
          route: {'id': 'run', 'vehicle_id': car.id, 'revision': 1},
        );
      }, OutboxEntityType.routeEvent);
      expect(api.recordedOps.single.payload['action'], {'kind': 'start'});
      expect((await repo.watch().first).single.syncStatus, 'active');
    },
  );

  test(
    'personal trips sync on completion and when logging a past trip',
    () async {
      final car = await seedVehicle();
      final repo = trips();
      final start = DateTime.now().subtract(const Duration(hours: 2));
      final id = await repo.start(
        vehicle: car.id,
        destination: 'Office',
        purpose: 'business',
        billable: null,
        reading: 100,
        startedAt: start,
      );
      expect(await db.select(db.outboxEntries).get(), isEmpty);
      final snapshot = await repo.read(id);
      await expectAutoSync(
        () => repo.finish(snapshot!, 110),
        OutboxEntityType.trip,
      );
      await expectAutoSync(
        () => repo.logPast(
          vehicle: car.id,
          destination: 'Home',
          purpose: 'personal',
          billable: false,
          startedAt: start.subtract(const Duration(hours: 2)),
          endedAt: start.subtract(const Duration(hours: 1)),
          startReading: 95,
          endReading: 100,
        ),
        OutboxEntityType.trip,
      );
    },
  );

  test(
    'attachment saves wait for outer commit even when the debounce expires',
    () async {
      final car = await seedVehicle();
      final docs = DocumentRepositoryImpl(
        db: db,
        outbox: outbox,
        syncEngine: sync,
      );
      await expectAutoSync(
        () => db.transaction(() async {
          await docs.add(
            userId: user,
            vehicleId: car.id,
            draft: const DocumentDraft(
              name: 'Invoice',
              category: DocumentCategory.invoice,
              links: [DocumentLink(kind: 'service_record', recordId: 'job')],
            ),
          );
          await Future<void>.delayed(const Duration(milliseconds: 30));
          expect(sync.state.phase, SyncPhase.idle);
          expect(api.recordedOps, isEmpty);
        }),
        OutboxEntityType.document,
      );
    },
  );

  test(
    'nested requests with the production delay drain once after commit',
    () async {
      final delayed = SyncEngine(
        db: db,
        api: api,
        mediaApi: FakeMediaApi(),
        currentUser: () => user,
        autoSyncEnabled: () => true,
      );
      addTearDown(delayed.dispose);
      final phases = <SyncPhase>[];
      final subscription = delayed.stream.listen(
        (state) => phases.add(state.phase),
      );
      addTearDown(subscription.cancel);
      final completed = delayed.stream.firstWhere(
        (state) => state.lastSyncedAt != null || state.hasError,
      );
      await db.transaction(() async {
        await db.transaction(() async {
          await outbox.enqueue(
            userId: user,
            entityType: 'expense',
            entityId: 'test',
            op: OutboxOp.upsert,
            payload: {},
          );
          delayed.requestSync();
        });
        delayed.requestSync();
      });
      final result = await completed.timeout(const Duration(seconds: 5));
      expect(result.phase, SyncPhase.idle);
      expect(api.recordedOps.single.entityId, 'test');
      expect(phases.where((phase) => phase == SyncPhase.syncing), hasLength(1));
    },
  );

  test(
    'a nested rollback drops its request even if the outer save succeeds',
    () async {
      await db.transaction(() async {
        await expectLater(
          db.transaction<void>(() async {
            sync.requestSync();
            throw StateError('failed child save');
          }),
          throwsStateError,
        );
      });
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(sync.state, same(SyncState.initial));
    },
  );

  test('rolled-back saves never schedule a sync', () async {
    await expectLater(
      db.transaction<void>(() async {
        await db.transaction(() async {
          await outbox.enqueue(
            userId: user,
            entityType: 'expense',
            entityId: 'expense',
            op: OutboxOp.upsert,
            payload: {},
          );
          sync.requestSync();
        });
        throw StateError('attachment failed');
      }),
      throwsStateError,
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(sync.state, same(SyncState.initial));
    expect(await db.select(db.outboxEntries).get(), isEmpty);
  });

  test(
    'disabling auto sync before commit leaves changes for manual sync',
    () async {
      await db.transaction(() async {
        await outbox.enqueue(
          userId: user,
          entityType: 'expense',
          entityId: 'expense',
          op: OutboxOp.upsert,
          payload: {},
        );
        sync.requestSync();
        enabled = false;
      });
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(sync.state, same(SyncState.initial));
      await sync.syncNow(force: true);
      expect(api.recordedOps.single.entityId, 'expense');
    },
  );
}
