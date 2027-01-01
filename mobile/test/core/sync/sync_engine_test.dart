import 'package:dco_mobile/features/garage/providers.dart';
import 'dart:async';
import 'dart:io';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/media/media_api.dart';
import 'package:dco_mobile/core/network/api_error.dart';
import 'package:dco_mobile/core/sync/outbox_models.dart';
import 'package:dco_mobile/core/sync/outbox_writer.dart';
import 'package:dco_mobile/core/sync/sync_api.dart';
import 'package:dco_mobile/core/sync/sync_engine.dart';
import 'package:dco_mobile/core/sync/sync_account_coordinator.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/config/app_config.dart';
import 'package:dco_mobile/features/auth/presentation/session_controller.dart';
import 'package:dco_mobile/features/auth/domain/entities/session.dart';

class SignedInSession extends SessionController {
  @override
  Future<Session?> build() async => Session.fromJson({
    'access_token': 'test',
    'refresh_token': 'test',
    'user': {
      'id': 'u1',
      'role': 'owner',
      'plan': 'free',
      'status': 'active',
      'email_verified': true,
    },
  });
}

class FakeSyncApi implements SyncApi {
  FakeSyncApi();

  final recordedOps = <SyncOperationDto>[];
  Completer<void>? beforePush;
  final enteredPush = Completer<void>();
  List<SyncPushResult> Function(List<SyncOperationDto> ops)? pushHandler;
  SyncPullPage Function(String cursor)? pullHandler;

  @override
  Future<List<SyncPushResult>> push(List<SyncOperationDto> operations) async {
    recordedOps.addAll(operations);
    if (!enteredPush.isCompleted) enteredPush.complete();
    if (beforePush != null) await beforePush!.future;
    if (pushHandler != null) return pushHandler!(operations);
    return operations
        .map(
          (op) => SyncPushResult(
            entityId: op.entityId,
            status: SyncPushStatus.applied,
          ),
        )
        .toList();
  }

  @override
  Future<SyncPullPage> pull(String cursor) {
    if (pullHandler != null) return Future.value(pullHandler!(cursor));
    return Future.value(const SyncPullPage(cursor: '', changes: []));
  }
}

class FakeMediaApi implements MediaApi {
  final uploads = <({String id, File file, MediaPurpose purpose})>[];
  String uploadedId = 'media-1';
  ApiError? uploadError;
  Future<void> Function(MediaPurpose)? onUpload;

  @override
  Future<MediaObject> upload({
    required String id,
    required File file,
    required MediaPurpose purpose,
    String? vehicleId,
  }) async {
    uploads.add((id: id, file: file, purpose: purpose));
    if (uploadError != null) throw uploadError!;
    await onUpload?.call(purpose);
    return MediaObject(id: uploadedId, contentType: 'image/jpeg', byteSize: 10);
  }

  @override
  Future<MediaObject> get(String mediaId) async {
    return MediaObject(id: mediaId, contentType: 'image/jpeg', byteSize: 10);
  }
}

void main() {
  late AppDatabase db;
  late FakeSyncApi api;
  late FakeMediaApi mediaApi;
  late OutboxWriter outbox;
  late SyncEngine engine;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    api = FakeSyncApi();
    mediaApi = FakeMediaApi();
    outbox = OutboxWriter(db);
    engine = SyncEngine(
      db: db,
      api: api,
      mediaApi: mediaApi,
      currentUser: () => 'u1',
      autoSyncEnabled: () => true,
      outbox: outbox,
      uuid: const Uuid(),
      debounce: Duration.zero,
    );
  });

  tearDown(() {
    engine.dispose();
    db.close();
  });

  Future<void> enqueue(
    String userId, {
    required String entityType,
    required String entityId,
    String op = 'upsert',
  }) {
    return outbox.enqueue(
      userId: userId,
      entityType: entityType,
      entityId: entityId,
      op: OutboxOp.upsert,
      payload: {'id': entityId},
    );
  }

  test(
    'pending count follows local writes, exhausted rows and acknowledgments',
    () async {
      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          recordDatabaseProvider.overrideWithValue(db),
        ],
      );
      final subscription = container.listen(
        pendingOutboxCountProvider,
        (_, _) {},
      );
      addTearDown(() {
        subscription.close();
        container.dispose();
      });
      expect(await container.read(pendingOutboxCountProvider.future), 0);
      final values = <int>[];
      final changes = container.listen(pendingOutboxCountProvider, (_, next) {
        if (next.hasValue) values.add(next.requireValue);
      });
      addTearDown(changes.close);
      Future<void> waitForCount(int count) async {
        for (
          var i = 0;
          i < 100 &&
              container.read(pendingOutboxCountProvider).valueOrNull != count;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        expect(container.read(pendingOutboxCountProvider).valueOrNull, count);
      }

      await enqueue('u1', entityType: OutboxEntityType.vehicle, entityId: 'v1');
      await waitForCount(1);
      await db
          .update(db.outboxEntries)
          .write(const OutboxEntriesCompanion(attemptCount: Value(5)));
      await engine.syncNow();
      expect(await container.read(pendingOutboxCountProvider.future), 1);
      await engine.syncNow(force: true);
      await waitForCount(0);
      expect(values, containsAllInOrder([1, 0]));
    },
  );

  for (final sourceType in [
    OutboxEntityType.serviceRecord,
    OutboxEntityType.fuelLog,
  ]) {
    test(
      '$sourceType and derived expense sharing UUID drain source first',
      () async {
        await outbox.enqueue(
          userId: 'u1',
          entityType: sourceType,
          entityId: 'shared',
          op: OutboxOp.upsert,
          payload: {'id': 'shared'},
        );
        await outbox.enqueue(
          userId: 'u1',
          entityType: OutboxEntityType.expense,
          entityId: 'shared',
          op: OutboxOp.upsert,
          payload: {'id': 'shared', '_currency_parent_id': 'shared'},
        );
        api.pushHandler = (ops) {
          expect(ops, hasLength(1));
          return [
            SyncPushResult(
              entityId: ops.single.entityId,
              status: SyncPushStatus.applied,
            ),
          ];
        };
        await engine.syncNow();
        expect(api.recordedOps.map((op) => op.entityType), [
          sourceType,
          'expense',
        ]);
        expect(await db.select(db.outboxEntries).get(), isEmpty);
        expect(engine.state.hasError, false);
      },
    );
    test('$sourceType rejection keeps same-ID expense waiting', () async {
      await outbox.enqueue(
        userId: 'u1',
        entityType: sourceType,
        entityId: 'shared',
        op: OutboxOp.upsert,
        payload: {'id': 'shared'},
      );
      await outbox.enqueue(
        userId: 'u1',
        entityType: OutboxEntityType.expense,
        entityId: 'shared',
        op: OutboxOp.upsert,
        payload: {'id': 'shared', '_currency_parent_id': 'shared'},
      );
      api.pushHandler = (ops) => [
        const SyncPushResult(
          entityId: 'shared',
          status: SyncPushStatus.rejected,
          error: ApiError(
            code: 'currency_mismatch',
            message: 'Currency changed',
          ),
        ),
      ];
      await engine.syncNow();
      expect(api.recordedOps.map((op) => op.entityType), [sourceType]);
      expect(await db.select(db.outboxEntries).get(), hasLength(2));
      expect(engine.state.errorCode, 'currency_mismatch');
    });
  }

  test('drains outbox in order and clears acked rows', () async {
    await enqueue('u1', entityType: OutboxEntityType.vehicle, entityId: 'v1');
    await enqueue('u1', entityType: OutboxEntityType.expense, entityId: 'e1');

    await engine.syncNow();

    expect(api.recordedOps.map((op) => op.entityId), ['v1', 'e1']);
    final remaining = await db.select(db.outboxEntries).get();
    expect(remaining, isEmpty);
    expect(engine.state.phase, SyncPhase.idle);
    expect(engine.state.lastSyncedAt, isNotNull);
  });

  test(
    'duplicate seeded fuel type remaps pending charge and retries it',
    () async {
      await db.into(db.fuelTypeRecords).insert(FuelTypeRecordsCompanion.insert(
        id: 'local', userId: 'u1', name: 'Electricity', kind: 'electric', unit: 'kWh',
        updatedAt: DateTime.now(), createdAt: DateTime.now()));
      await outbox.enqueue(
        userId: 'u1',
        entityType: 'fuel_type',
        entityId: 'local',
        op: OutboxOp.upsert,
        payload: {
          'id': 'local',
          'name': 'Electricity',
          'kind': 'electric',
          'unit': 'kWh',
        },
      );
      await outbox.enqueue(
        userId: 'u1',
        entityType: 'fuel_log',
        entityId: 'charge',
        op: OutboxOp.upsert,
        payload: {'id': 'charge', 'fuel_type_id': 'local', 'cost': 7500},
      );
      api.pushHandler = (ops) => ops.map((op) {
        if (op.entityType == 'fuel_type') {
          return SyncPushResult(
            entityId: op.entityId,
            status: SyncPushStatus.conflict,
            error: const ApiError(
              code: 'name_taken',
              message: 'Already exists',
              details: {
                'existing_fuel_type': {
                  'id': 'server',
                  'name': 'Electricity',
                  'kind': 'electric',
                  'unit': 'kWh',
                },
              },
            ),
          );
        }
        return SyncPushResult(
          entityId: op.entityId,
          status: op.payload['fuel_type_id'] == 'server'
              ? SyncPushStatus.applied
              : SyncPushStatus.rejected,
          error: const ApiError(
            code: 'invalid_fuel_type',
            message: 'Unknown fuel type',
          ),
        );
      }).toList();
      await engine.syncNow(force: true);
      expect(engine.state.phase, SyncPhase.idle);
      expect(await db.select(db.outboxEntries).get(), isEmpty);
      expect(api.recordedOps.last.payload['fuel_type_id'], 'server');
      expect(api.recordedOps.last.payload['cost'], 7500);
      expect((await db.select(db.fuelTypeRecords).get()).single.id, 'server');
    },
  );

  test('offline mixed changes survive restart and drain on reconnect', () async {
    for (final type in ['fuel_log', 'service_record', 'expense', 'vehicle']) {
      await enqueue('u1', entityType: type, entityId: type);
    }
    api.pushHandler = (_) =>
        throw const ApiError(code: 'network', message: 'offline');
    await engine.syncNow(force: true);
    expect(engine.state.phase, SyncPhase.error);
    expect(await db.select(db.outboxEntries).get(), hasLength(4));
    engine.dispose();
    engine = SyncEngine(
      db: db,
      api: api,
      mediaApi: mediaApi,
      currentUser: () => 'u1',
      autoSyncEnabled: () => true,
      outbox: outbox,
    );
    await engine.syncNow(force: true);
    expect(await db.select(db.outboxEntries).get(), hasLength(4));
    api.pushHandler = null;
    await engine.syncNow(force: true);
    expect(engine.state.phase, SyncPhase.idle);
    expect(await db.select(db.outboxEntries).get(), isEmpty);
  });

  test(
    'only a completed pull confirms the account garage has loaded',
    () async {
      api.pullHandler = (_) =>
          throw const ApiError(code: 'network', message: 'offline');
      await engine.syncNow();
      final query = db.select(db.appMeta)
        ..where((row) => row.key.equals('garage_loaded:u1'));
      expect(await query.getSingleOrNull(), isNull);
      api.pullHandler = (_) => const SyncPullPage(cursor: '', changes: []);
      await engine.syncNow();
      expect((await query.getSingle()).value, 'true');
      api.pullHandler = (_) =>
          throw const ApiError(code: 'network', message: 'offline');
      await engine.syncNow();
      expect((await query.getSingle()).value, 'true');
    },
  );

  test(
    'first garage check pulls even when automatic sync is disabled',
    () async {
      var pulls = 0;
      api.pullHandler = (_) {
        pulls++;
        return const SyncPullPage(cursor: '', changes: []);
      };
      final manualEngine = SyncEngine(
        db: db,
        api: api,
        mediaApi: mediaApi,
        currentUser: () => 'u1',
        autoSyncEnabled: () => false,
      );
      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          recordDatabaseProvider.overrideWithValue(db),
          syncEngineProvider.overrideWithValue(manualEngine),
          appConfigProvider.overrideWithValue(
            const AppConfig(
              apiBaseUrl: 'http://localhost',
              jwtOwnerAud: 'dco-owner',
              mockAuth: false,
              analyticsEnabled: false,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(manualEngine.dispose);
      final loaded = Completer<void>();
      final subscription = container.listen(garageLoadedProvider, (_, next) {
        if (next.valueOrNull == true && !loaded.isCompleted) loaded.complete();
      });
      addTearDown(subscription.close);
      await manualEngine.stream.firstWhere(
        (state) => state.lastSyncedAt != null,
      );
      await container.pump();
      expect(pulls, 1);
      await loaded.future;
      expect(container.read(garageLoadedProvider).valueOrNull, isTrue);
    },
  );

  test('late status subscribers receive the current engine state', () async {
    expect((await engine.stream.first).phase, SyncPhase.idle);
    await engine.syncNow();
    final completed = await engine.stream.first;
    expect(completed.phase, SyncPhase.idle);
    expect(completed.lastSyncedAt, isNotNull);
  });

  test(
    'replacement scoped engines automatically pull without an app event',
    () async {
      var pulls = 0;
      api.pullHandler = (_) {
        pulls++;
        return const SyncPullPage(cursor: '', changes: []);
      };
      final container = ProviderContainer(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(
              apiBaseUrl: 'http://localhost',
              jwtOwnerAud: 'owner',
              mockAuth: true,
              analyticsEnabled: false,
            ),
          ),
          sessionControllerProvider.overrideWith(SignedInSession.new),
          appDatabaseProvider.overrideWithValue(db),
          syncApiProvider.overrideWithValue(api),
          mediaApiProvider.overrideWithValue(mediaApi),
        ],
      );
      try {
        await container.read(sessionControllerProvider.future);
        for (var scope = 0; scope < 2; scope++) {
          final scoped = container.read(syncEngineProvider);
          await scoped.stream
              .firstWhere((state) => state.lastSyncedAt != null)
              .timeout(const Duration(seconds: 5));
          expect(pulls, scope + 1);
          container.invalidate(syncEngineProvider);
        }
      } finally {
        container.dispose();
      }
    },
  );

  test('rejected op is kept with attempt count and error', () async {
    await enqueue('u1', entityType: OutboxEntityType.vehicle, entityId: 'v1');
    await enqueue('u1', entityType: OutboxEntityType.expense, entityId: 'e1');
    api.pushHandler = (ops) => ops
        .map(
          (op) => op.entityId == 'v1'
              ? const SyncPushResult(
                  entityId: 'v1',
                  status: SyncPushStatus.rejected,
                  error: ApiError(code: 'validation', message: 'bad payload'),
                )
              : SyncPushResult(
                  entityId: op.entityId,
                  status: SyncPushStatus.applied,
                ),
        )
        .toList();

    await engine.syncNow();

    final rows = await db.select(db.outboxEntries).get();
    final rejected = rows.where((row) => row.entityId == 'v1').single;
    expect(rejected.attemptCount, 1);
    expect(rejected.lastError, 'bad payload');
    expect(engine.state.errorCode, 'validation');
    expect(engine.state.lastSyncedAt, isNull);
    expect(rows.where((row) => row.entityId == 'e1'), isEmpty);
  });

  test('dead-lettered ops stop being pushed', () async {
    await (db
        .into(db.outboxEntries)
        .insert(
          OutboxEntriesCompanion.insert(
            userId: 'u1',
            entityType: OutboxEntityType.vehicle,
            entityId: 'v-dead',
            op: 'upsert',
            payload: '{}',
            clientTs: DateTime.now().toUtc(),
            attemptCount: const Value(5),
          ),
        ));

    await engine.syncNow();

    expect(api.recordedOps, isEmpty);
    final row = await db.select(db.outboxEntries).getSingle();
    expect(row.entityId, 'v-dead');
  });

  test(
    'manual retry recovers exhausted rows without un-parking conflicts or other users',
    () async {
      for (final id in ['retry', 'parked', 'other']) {
        await enqueue(
          id == 'other' ? 'u2' : 'u1',
          entityType: OutboxEntityType.vehicle,
          entityId: id,
        );
      }
      await db
          .update(db.outboxEntries)
          .write(const OutboxEntriesCompanion(attemptCount: Value(5)));
      await (db.update(db.outboxEntries)
            ..where((r) => r.entityId.equals('parked')))
          .write(const OutboxEntriesCompanion(parked: Value(true)));

      await engine.syncNow();
      expect(api.recordedOps, isEmpty);
      expect(engine.state.hasError, true);
      await engine.syncNow(force: true);

      expect(api.recordedOps.map((op) => op.entityId), ['retry']);
      final remaining = await db.select(db.outboxEntries).get();
      expect(remaining.map((row) => row.entityId), ['parked', 'other']);
      expect(remaining.every((row) => row.attemptCount == 5), true);
    },
  );

  test('a rejected first batch does not starve unrelated records', () async {
    final smallBatchEngine = SyncEngine(
      db: db,
      api: api,
      mediaApi: mediaApi,
      currentUser: () => 'u1',
      autoSyncEnabled: () => true,
      batchSize: 1,
    );
    addTearDown(smallBatchEngine.dispose);
    await enqueue('u1', entityType: OutboxEntityType.vehicle, entityId: 'bad');
    await enqueue('u1', entityType: OutboxEntityType.expense, entityId: 'good');
    api.pushHandler = (ops) => ops
        .map(
          (op) => SyncPushResult(
            entityId: op.entityId,
            status: op.entityId == 'bad'
                ? SyncPushStatus.rejected
                : SyncPushStatus.applied,
            error: op.entityId == 'bad'
                ? const ApiError(code: 'validation', message: 'bad')
                : null,
          ),
        )
        .toList();

    await smallBatchEngine.syncNow();

    expect(api.recordedOps.map((op) => op.entityId), ['bad', 'good']);
    expect((await db.select(db.outboxEntries).getSingle()).attemptCount, 1);
    expect(smallBatchEngine.state.errorCode, 'validation');
  });

  test('network failure keeps the queue and reports error state', () async {
    await enqueue('u1', entityType: OutboxEntityType.vehicle, entityId: 'v1');
    api.pushHandler = (ops) =>
        throw const ApiError(code: 'network', message: 'offline');

    await engine.syncNow();

    expect(engine.state.hasError, true);
    expect(engine.state.errorCode, 'network');
    final rows = await db.select(db.outboxEntries).get();
    expect(rows, hasLength(1));
  });

  test("only the signed-in user's rows are drained", () async {
    await enqueue(
      'u2',
      entityType: OutboxEntityType.vehicle,
      entityId: 'other',
    );

    await engine.syncNow();

    expect(api.recordedOps, isEmpty);
    final rows = await db.select(db.outboxEntries).get();
    expect(rows, hasLength(1));
  });

  test('pull applies changes and persists the cursor', () async {
    api.pullHandler = (cursor) => SyncPullPage(
      cursor: 'cursor-2',
      changes: [
        SyncChange(
          entityType: OutboxEntityType.vehicle,
          entityId: 'v1',
          op: SyncChangeOp.upsert,
          payload: {
            'id': 'v1',
            'user_id': 'u1',
            'name': 'From server',
            'make': 'Toyota',
            'model': 'Camry',
            'year': 2022,
            'license_plate': 'XYZ999',
            'fuel_type': 'petrol',
            'mileage': 5000.0,
            'updated_at': '2026-01-02T10:00:00.000Z',
          },
          serverTs: DateTime.parse('2026-01-02T10:00:00.000Z'),
        ),
      ],
    );

    await engine.syncNow();

    final vehicle = await (db.select(
      db.vehicleRecords,
    )..where((r) => r.id.equals('v1'))).getSingle();
    expect(vehicle.name, 'From server');
    final cursorRow = await (db.select(
      db.appMeta,
    )..where((m) => m.key.equals('sync_cursor:u1'))).getSingle();
    expect(cursorRow.value, 'cursor-2');
  });

  test('cursor persists across multiple sync cycles', () async {
    var callCount = 0;
    api.pullHandler = (cursor) {
      callCount++;
      if (callCount == 1) {
        return const SyncPullPage(cursor: 'page1', changes: []);
      }
      if (callCount == 2) {
        return SyncPullPage(
          cursor: 'page2',
          changes: [
            SyncChange(
              entityType: OutboxEntityType.vehicle,
              entityId: 'v-pulled',
              op: SyncChangeOp.upsert,
              payload: {
                'id': 'v-pulled',
                'user_id': 'u1',
                'name': 'Synced vehicle',
                'make': 'Honda',
                'model': 'Civic',
                'year': 2023,
                'license_plate': 'ABC',
                'fuel_type': 'petrol',
                'mileage': 100.0,
                'updated_at': '2026-01-01T00:00:00.000Z',
              },
              serverTs: DateTime.parse('2026-01-01T00:00:00.000Z'),
            ),
          ],
        );
      }
      return const SyncPullPage(cursor: 'page2', changes: []);
    };

    await engine.syncNow();
    expect(callCount, 1);
    final cursor1 = await (db.select(
      db.appMeta,
    )..where((m) => m.key.equals('sync_cursor:u1'))).getSingleOrNull();
    expect(cursor1?.value, 'page1');

    await engine.syncNow();
    expect(callCount, 3);
    final vehicle = await (db.select(
      db.vehicleRecords,
    )..where((r) => r.id.equals('v-pulled'))).getSingleOrNull();
    expect(vehicle?.name, 'Synced vehicle');
    final cursor2 = await (db.select(
      db.appMeta,
    )..where((m) => m.key.equals('sync_cursor:u1'))).getSingleOrNull();
    expect(cursor2?.value, 'page2');
  });

  test('pull pages are followed until empty', () async {
    var calls = 0;
    api.pullHandler = (cursor) {
      calls++;
      if (calls == 1) {
        return SyncPullPage(cursor: 'c1', changes: const []);
      }
      return const SyncPullPage(cursor: 'c1', changes: []);
    };

    await engine.syncNow();

    expect(calls, 1);
  });

  test(
    'account transition waits for in-flight sync and prevents another drain',
    () async {
      api.beforePush = Completer<void>();
      await enqueue('u1', entityType: OutboxEntityType.vehicle, entityId: 'v1');
      final running = engine.syncNow();
      await api.enteredPush.future;
      var paused = false;
      final pause = engine.pauseForAccountChange().then((_) => paused = true);
      await Future<void>.delayed(Duration.zero);
      expect(paused, false);
      api.beforePush!.complete();
      await running;
      await pause;
      expect(paused, true);
      expect(engine.state.phase, SyncPhase.idle);
      await enqueue('u1', entityType: OutboxEntityType.vehicle, entityId: 'v2');
      await engine.syncNow(force: true);
      expect(api.recordedOps.map((op) => op.entityId), ['v1']);
    },
  );

  test(
    'replacement engine stays paused until account transition completes',
    () async {
      final coordinator = SyncAccountCoordinator();
      await coordinator.pause();
      coordinator.register(engine);
      await enqueue('u1', entityType: OutboxEntityType.vehicle, entityId: 'v1');
      await engine.syncNow(force: true);
      expect(api.recordedOps, isEmpty);
      coordinator.resume();
      await api.enteredPush.future;
      await coordinator.pause();
      expect(api.recordedOps.map((op) => op.entityId), ['v1']);
      coordinator.unregister(engine);
    },
  );

  test(
    'attachment uploads stay within the current account after account switching',
    () async {
      final dir = await Directory.systemTemp.createTemp('dco_account_media');
      final file = File('${dir.path}/receipt.jpg')..writeAsBytesSync([1, 2, 3]);
      addTearDown(() => dir.delete(recursive: true));
      final now = DateTime.now().toUtc();
      for (final user in ['u1', 'u2']) {
        await db
            .into(db.vehicleRecords)
            .insert(
              VehicleRecordsCompanion.insert(
                id: 'vehicle-$user',
                userId: user,
                name: 'Car',
                make: 'Toyota',
                model: 'Camry',
                year: 2022,
                licensePlate: user,
                fuelType: 'petrol',
                mileage: 10,
                updatedAt: now,
                createdAt: now,
              ),
            );
        await db
            .into(db.expenseRecords)
            .insert(
              ExpenseRecordsCompanion.insert(
                id: 'expense-$user',
                vehicleId: 'vehicle-$user',
                category: 'fuel',
                amount: 10,
                incurredOn: now,
                receiptLocalPath: Value(file.path),
                updatedAt: now,
                createdAt: now,
              ),
            );
        await db
            .into(db.documentRecords)
            .insert(
              DocumentRecordsCompanion.insert(
                id: 'document-$user',
                vehicleId: 'vehicle-$user',
                name: 'Registration',
                category: 'registration',
                localFilePath: Value(file.path),
                updatedAt: now,
                createdAt: now,
              ),
            );
        await db
            .into(db.serviceRecordRows)
            .insert(
              ServiceRecordRowsCompanion.insert(
                id: 'service-$user',
                vehicleId: 'vehicle-$user',
                title: 'Service',
                servicedOn: now,
                odometer: const Value(10.0),
                totalCost: 10,
                receiptLocalPath: Value(file.path),
                updatedAt: now,
                createdAt: now,
              ),
            );
      }
      await engine.syncNow();
      expect(mediaApi.uploads.length, 3);
      expect(api.recordedOps.map((op) => op.entityId).toSet(), {
        'expense-u1',
        'document-u1',
        'service-u1',
      });
      expect(
        (await (db.select(
          db.expenseRecords,
        )..where((r) => r.id.equals('expense-u2'))).getSingle()).receiptMediaId,
        isNull,
      );
      expect(
        (await (db.select(
          db.documentRecords,
        )..where((r) => r.id.equals('document-u2'))).getSingle()).mediaId,
        isNull,
      );
      expect(
        (await (db.select(
          db.serviceRecordRows,
        )..where((r) => r.id.equals('service-u2'))).getSingle()).receiptMediaId,
        isNull,
      );
    },
  );

  test('late uploads cannot restore a removed expense photo or replace a newer service photo', () async {
    final dir = await Directory.systemTemp.createTemp('receipt-replaced');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/old.jpg')..writeAsBytesSync([1, 2, 3]);
    final now = DateTime.now().toUtc();
    await db
        .into(db.expenseRecords)
        .insert(
          ExpenseRecordsCompanion.insert(
            id: 'expense',
            vehicleId: 'v1',
            category: 'fuel',
            amount: 10,
            incurredOn: now,
            receiptLocalPath: Value(file.path),
            createdBy: const Value('u1'),
            updatedAt: now,
            createdAt: now,
          ),
        );
    await db
        .into(db.serviceRecordRows)
        .insert(
          ServiceRecordRowsCompanion.insert(
            id: 'service',
            vehicleId: 'v1',
            title: 'Service',
            servicedOn: now,
            totalCost: 10,
            receiptLocalPath: Value(file.path),
            createdBy: const Value('u1'),
            updatedAt: now,
            createdAt: now,
          ),
        );
    mediaApi.onUpload = (purpose) async {
      if (purpose == MediaPurpose.expenseReceipt) {
        await db
            .update(db.expenseRecords)
            .write(
              const ExpenseRecordsCompanion(receiptLocalPath: Value(null)),
            );
      } else {
        await db
            .update(db.serviceRecordRows)
            .write(
              const ServiceRecordRowsCompanion(
                receiptLocalPath: Value('new.jpg'),
              ),
            );
      }
    };

    await engine.syncNow();

    expect(mediaApi.uploads, hasLength(2));
    expect(engine.state.phase, SyncPhase.idle);
    expect(api.recordedOps, isEmpty);
    expect(
      (await db.select(db.expenseRecords).getSingle()).receiptMediaId,
      isNull,
    );
    final service = await db.select(db.serviceRecordRows).getSingle();
    expect(service.receiptMediaId, isNull);
    expect(service.receiptLocalPath, 'new.jpg');
  });

  test('pending media bytes upload then link via follow-up upsert', () async {
    final dir = await Directory.systemTemp.createTemp('dco_media_test');
    final file = File('${dir.path}/photo.jpg')
      ..writeAsBytesSync(List.filled(16, 1));
    addTearDown(() => dir.delete(recursive: true));

    await db
        .into(db.vehicleRecords)
        .insert(
          VehicleRecordsCompanion.insert(
            id: 'v1',
            userId: 'u1',
            name: 'Daily',
            make: 'Toyota',
            model: 'Camry',
            year: 2022,
            licensePlate: 'ABC123',
            fuelType: 'petrol',
            mileage: 1000,
            photoLocalPath: Value(file.path),
            updatedAt: DateTime.now().toUtc(),
            createdAt: DateTime.now().toUtc(),
          ),
        );

    await engine.syncNow();

    expect(mediaApi.uploads.single.purpose, MediaPurpose.vehiclePhoto);
    final vehicle = await (db.select(
      db.vehicleRecords,
    )..where((r) => r.id.equals('v1'))).getSingle();
    expect(vehicle.photoMediaId, 'media-1');

    final linkOp = api.recordedOps.where((op) => op.entityId == 'v1').single;
    expect(linkOp.payload['photo_media_id'], 'media-1');

    final remaining = await db.select(db.outboxEntries).get();
    expect(remaining, isEmpty);
  });

  test(
    'quota rejection retains the file and retries the same upload ID',
    () async {
      final dir = await Directory.systemTemp.createTemp('dco_quota_test');
      final file = File('${dir.path}/receipt.jpg')
        ..writeAsBytesSync([255, 216, 255]);
      addTearDown(() => dir.delete(recursive: true));
      await db
          .into(db.documentRecords)
          .insert(
            DocumentRecordsCompanion.insert(
              id: 'doc1',
              vehicleId: 'v1',
              name: 'Invoice',
              category: 'invoice',
              localFilePath: Value(file.path),
              createdBy: const Value('u1'),
              updatedAt: DateTime.now().toUtc(),
              createdAt: DateTime.now().toUtc(),
            ),
          );
      mediaApi.uploadError = const ApiError(
        code: 'LIMIT_EXCEEDED',
        message: 'Storage full',
      );
      await engine.syncNow();
      expect(file.existsSync(), isTrue);
      expect((await db.select(db.documentRecords).getSingle()).mediaId, isNull);
      expect(
        (await (db.select(db.appMeta)
                  ..where((r) => r.key.equals('media_error:${file.path}')))
                .getSingle())
            .value,
        'LIMIT_EXCEEDED',
      );
      final retryId = mediaApi.uploads.single.id;
      mediaApi.uploadError = null;
      await engine.syncNow();
      expect(mediaApi.uploads.last.id, retryId);
      expect(
        (await db.select(db.documentRecords).getSingle()).mediaId,
        'media-1',
      );
      expect(
        await (db.select(db.appMeta)
              ..where((r) => r.key.equals('media_error:${file.path}')))
            .getSingleOrNull(),
        isNull,
      );
    },
  );

  test('signed-out engine does nothing', () async {
    final signedOut = SyncEngine(
      db: db,
      api: api,
      mediaApi: mediaApi,
      currentUser: () => null,
      autoSyncEnabled: () => true,
      debounce: Duration.zero,
    );
    await enqueue('u1', entityType: OutboxEntityType.vehicle, entityId: 'v1');

    await signedOut.syncNow();

    expect(api.recordedOps, isEmpty);
    expect(signedOut.state.phase, SyncPhase.idle);
    signedOut.dispose();
  });
}
