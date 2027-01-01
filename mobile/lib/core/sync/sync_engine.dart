import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Private fields with public constructor names.
// ignore_for_file: prefer_initializing_formals

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../database/document_links.dart';
import '../media/media_api.dart';
import '../network/api_error.dart';
import 'change_applier.dart';
import 'outbox_models.dart';
import 'outbox_writer.dart';
import 'sync_api.dart';

enum SyncPhase { idle, syncing, error }

class SyncState {
  const SyncState({
    this.phase = SyncPhase.idle,
    this.lastSyncedAt,
    this.message,
    this.errorCode,
    this.autoSyncEnabled = true,
  });

  final SyncPhase phase;
  final DateTime? lastSyncedAt;

  /// Legacy human-readable detail. UI must localize [errorCode] instead of
  /// showing this text, which may contain server/developer wording.
  final String? message;

  /// Stable code from the failed API call (for example `network` or
  /// `server`). Presentation maps it to a localized message.
  final String? errorCode;
  final bool autoSyncEnabled;

  bool get hasError => phase == SyncPhase.error;

  bool completedSince(SyncState? previous) =>
      phase == SyncPhase.idle &&
      lastSyncedAt != null &&
      lastSyncedAt != previous?.lastSyncedAt;

  SyncState copyWith({
    SyncPhase? phase,
    DateTime? lastSyncedAt,
    String? message,
    String? errorCode,
    bool? autoSyncEnabled,
  }) {
    return SyncState(
      phase: phase ?? this.phase,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      message: message ?? this.message,
      errorCode: errorCode ?? this.errorCode,
      autoSyncEnabled: autoSyncEnabled ?? this.autoSyncEnabled,
    );
  }

  static const initial = SyncState();
}

/// Offline-first drain: local writes are already queued in the outbox.
/// Pushes queued operations in order, uploads pending media bytes, then
/// pulls the server change log. UI keeps reading Drift throughout.
class SyncEngine {
  SyncEngine({
    required AppDatabase db,
    required SyncApi api,
    required MediaApi mediaApi,
    required String? Function() currentUser,
    required bool Function() autoSyncEnabled,
    this.afterPull,
    this.afterVehicleAccessChanged,
    OutboxWriter? outbox,
    ChangeApplier? applier,
    Uuid uuid = const Uuid(),
    Duration debounce = const Duration(seconds: 1),
    int batchSize = 25,
    int maxAttempts = 5,
    DateTime Function()? now,
  }) : _db = db,
       _api = api,
       _mediaApi = mediaApi,
       _currentUser = currentUser,
       _autoSyncEnabled = autoSyncEnabled,
       _outbox = outbox ?? OutboxWriter(db),
       _applier = applier ?? ChangeApplier(db),
       _uuid = uuid,
       _debounce = debounce,
       _batchSize = batchSize,
       _maxAttempts = maxAttempts,
       _now = now ?? DateTime.now;

  final AppDatabase _db;
  final SyncApi _api;
  final MediaApi _mediaApi;
  final String? Function() _currentUser;
  final bool Function() _autoSyncEnabled;
  final OutboxWriter _outbox;
  final ChangeApplier _applier;
  final Future<void> Function(String user)? afterPull;
  final Future<void> Function(String user)? afterVehicleAccessChanged;
  final Uuid _uuid;
  final Duration _debounce;
  final int _batchSize;
  final int _maxAttempts;
  final DateTime Function() _now;

  Timer? _timer;
  bool _running = false;
  bool _pausedForAccountChange = false;
  Completer<void>? _finished;
  bool _queuedAfterRun = false;
  bool _queuedForce = false;
  SyncState _state = SyncState.initial;
  final _states = StreamController<SyncState>.broadcast();

  SyncState get state => _state;
  Stream<SyncState> get stream => Stream.multi((controller) {
    final subscription = _states.stream.listen(
      controller.add,
      onError: controller.addError,
      onDone: controller.close,
    );
    // New subscribers must not retain a prior account's status while this
    // engine is idle, or miss completion before their subscription starts.
    controller.add(_state);
    controller.onCancel = subscription.cancel;
  });

  Future<void> pauseForAccountChange() async {
    _pausedForAccountChange = true;
    _timer?.cancel();
    final finished = _finished;
    if (finished != null) await finished.future;
    _queuedAfterRun = false;
    _queuedForce = false;
  }

  Future<void> flushForAccountChange() async {
    await pauseForAccountChange();
    _pausedForAccountChange = false;
    try {
      await syncNow(force: true);
    } finally {
      await pauseForAccountChange();
    }
  }

  void resumeAfterAccountChange({bool sync = true}) {
    _pausedForAccountChange = false;
    if (sync && _currentUser() != null) unawaited(syncNow());
  }

  bool get _canScheduleSync =>
      !_states.isClosed && !_pausedForAccountChange && _autoSyncEnabled();

  void requestSync() {
    if (!_canScheduleSync) return;
    // A timer created in a Drift transaction retains its closed executor.
    _db.afterCommit(_scheduleSync);
  }

  void _scheduleSync() {
    if (!_canScheduleSync) return;
    _timer?.cancel();
    _timer = Timer(_debounce, syncNow);
  }

  /// Immediate drain used after login or connectivity regain.
  /// If called manually (from Sync Now button), [force] should be true
  /// to bypass auto-sync setting and retry exhausted, non-parked entries.
  Future<void> syncNow({bool force = false}) async {
    if (_pausedForAccountChange || (!force && !_autoSyncEnabled())) return;
    _timer?.cancel();
    if (_running) {
      _queuedAfterRun = true;
      _queuedForce |= force;
      return;
    }
    _running = true;
    _finished = Completer<void>();
    _emit(
      SyncState(phase: SyncPhase.syncing, lastSyncedAt: _state.lastSyncedAt),
    );
    try {
      final userId = _currentUser();
      if (userId == null || userId.isEmpty) {
        _emit(
          SyncState(phase: SyncPhase.idle, lastSyncedAt: _state.lastSyncedAt),
        );
        return;
      }
      if (force) {
        // Manual retry revives exhausted rows, but never bypasses parked conflicts.
        await (_db.update(_db.outboxEntries)..where(
              (row) => row.userId.equals(userId) & row.parked.equals(false),
            ))
            .write(const OutboxEntriesCompanion(attemptCount: Value(0)));
      }
      if (_outbox.derivesExpenses) await _uploadPendingMedia(userId);
      var vehicleAccessChanged = await _pushAll(userId);
      if (_pausedForAccountChange) return;
      final linked = await _uploadPendingMedia(userId);
      if (linked > 0) {
        vehicleAccessChanged = await _pushAll(userId) || vehicleAccessChanged;
      }
      final pulledArchive = await _pullAll(userId);
      if (pulledArchive && !_pausedForAccountChange) {
        final unparked = await _requeueVehicleCreatesAtLimit(userId);
        if (unparked > 0 && await _pushAll(userId)) {
          await _pullAll(userId);
        }
      }
      if ((vehicleAccessChanged || pulledArchive) && !_pausedForAccountChange) {
        await afterVehicleAccessChanged?.call(userId);
      }
      if (!_pausedForAccountChange) await afterPull?.call(userId);
      final remaining =
          await (_db.select(_db.outboxEntries)
                ..where((row) => row.userId.equals(userId))
                ..orderBy([(row) => OrderingTerm.asc(row.id)])
                ..limit(1))
              .getSingleOrNull();
      if (remaining != null) {
        throw ApiError(
          code: remaining.errorCode ?? 'sync_pending',
          message: remaining.lastError ?? 'Changes are still waiting to sync',
        );
      }
      _emit(SyncState(phase: SyncPhase.idle, lastSyncedAt: _now()));
    } on ApiError catch (error) {
      _emit(
        SyncState(
          phase: SyncPhase.error,
          lastSyncedAt: _state.lastSyncedAt,
          message: error.message,
          errorCode: error.code,
        ),
      );
    } catch (_) {
      // Non-ApiError failures (drift/type errors while applying a change)
      // must not leave the UI stuck on "syncing" with no feedback.
      _emit(
        SyncState(
          phase: SyncPhase.error,
          lastSyncedAt: _state.lastSyncedAt,
          message: 'Sync failed',
          errorCode: 'unknown',
        ),
      );
    } finally {
      if (_pausedForAccountChange) {
        _emit(
          SyncState(phase: SyncPhase.idle, lastSyncedAt: _state.lastSyncedAt),
        );
      }
      _running = false;
      _finished?.complete();
      _finished = null;
      if (_queuedAfterRun) {
        _queuedAfterRun = false;
        final forceNext = _queuedForce;
        _queuedForce = false;
        if (forceNext) {
          unawaited(syncNow(force: true));
        } else {
          requestSync();
        }
      }
    }
  }

  Future<int> _requeueVehicleCreatesAtLimit(String userId) {
    return (_db.update(_db.outboxEntries)..where(
          (entry) =>
              entry.userId.equals(userId) &
              entry.entityType.equals(OutboxEntityType.vehicle) &
              entry.op.equals(OutboxOp.upsert.storage) &
              entry.parked.equals(true) &
              entry.errorCode.equals('LIMIT_EXCEEDED'),
        ))
        .write(
          const OutboxEntriesCompanion(
            parked: Value(false),
            attemptCount: Value(0),
          ),
        );
  }

  Future<bool> _pushAll(String userId) async {
    var vehicleAccessChanged = false;
    await (_db.update(_db.outboxEntries)..where(
          (row) =>
              row.userId.equals(userId) &
              row.entityType.equals(OutboxEntityType.vehicle) &
              row.op.equals(OutboxOp.archive.storage) &
              row.parked.equals(true) &
              row.errorCode.equals('vehicle_read_only'),
        ))
        .write(
          const OutboxEntriesCompanion(
            parked: Value(false),
            attemptCount: Value(0),
          ),
        );
    final attempted = <int>{};
    while (true) {
      if (_pausedForAccountChange) return vehicleAccessChanged;
      final pending =
          await (_db.select(_db.outboxEntries)
                ..where((r) => r.userId.equals(userId))
                ..orderBy([(r) => OrderingTerm.asc(r.id)]))
              .get();
      bool isArchive(OutboxEntry row) =>
          row.entityType == OutboxEntityType.vehicle &&
          row.op == OutboxOp.archive.storage;
      final archives = pending
          .where(isArchive)
          .map((row) => row.entityId)
          .toSet();
      final ordered = [
        ...pending.where(isArchive),
        ...pending.where((row) => !isArchive(row)),
      ];
      final blocked = pending
          .where((r) => r.parked)
          .map((r) => '${r.entityType}:${r.entityId}')
          .toSet();
      final pendingSourceIds = pending
          .where(
            (r) =>
                r.entityType == OutboxEntityType.serviceRecord ||
                r.entityType == OutboxEntityType.fuelLog,
          )
          .map((r) => r.entityId)
          .toSet();
      final parents = <String, String>{};
      for (final row in pending) {
        final parent = (jsonDecode(
          row.payload,
        ) as Map<String, dynamic>)['_currency_parent_id'];
        if (parent is String) {
          parents['${row.entityType}:${row.entityId}'] = parent;
        }
      }
      final seen = <String>{};
      final batchIds = <String>{};
      final rows = ordered
          .where((row) {
            final archive = isArchive(row);
            if (!archive && archives.isNotEmpty) {
              // The server must release capacity before it sees a replacement.
              if (row.entityType == OutboxEntityType.vehicle) return false;
              final vehicleId = (jsonDecode(
                row.payload,
              ) as Map<String, dynamic>)['vehicle_id'];
              if (archives.contains(vehicleId)) return false;
            }
            if (!seen.add('${row.entityType}:${row.entityId}')) return false;
            final key = '${row.entityType}:${row.entityId}';
            final parent = parents[key];
            // A derived expense waits for its source, including a rejected source.
            return !attempted.contains(row.id) &&
                !row.parked &&
                (archive || !blocked.contains(key)) &&
                row.attemptCount < _maxAttempts &&
                !pendingSourceIds.contains(parent) &&
                // Push responses identify results by UUID only.
                batchIds.add(row.entityId);
          })
          .take(_batchSize)
          .toList();
      if (rows.isEmpty) return vehicleAccessChanged;

      final operations = rows
          .map(
            (row) => SyncOperationDto(
              entityType: row.entityType,
              entityId: row.entityId,
              op: row.op,
              payload: jsonDecode(row.payload) as Map<String, dynamic>,
              clientTs: row.clientTs,
            ),
          )
          .toList();
      attempted.addAll(rows.map((row) => row.id));
      final results = await _api.push(operations);
      final byEntityId = {
        for (final result in results) result.entityId: result,
      };

      for (final row in rows) {
        final result = byEntityId[row.entityId];
        if (result != null && result.acked) {
          if (row.entityType == OutboxEntityType.vehicle) {
            vehicleAccessChanged = true;
          }
          if (row.entityType == OutboxEntityType.document) {
            final media = (jsonDecode(row.payload) as Map)['media_id'];
            if (media is String) {
              await forgetDocumentMedia(_db, row.entityId, acknowledged: media);
            }
          }
          if (isArchive(row)) {
            await _applier.apply(
              SyncChange(
                entityType: row.entityType,
                entityId: row.entityId,
                op: SyncChangeOp.archive,
                payload: const {},
                serverTs: _now().toUtc(),
              ),
              userId: userId,
            );
            await _requeueVehicleCreatesAtLimit(userId);
          }
          await (_db.delete(
            _db.outboxEntries,
          )..where((r) => r.id.equals(row.id))).go();
          continue;
        }
        final reason =
            result?.error?.message ?? result?.status.name ?? 'no_result';
        // Plan-limit rejections park immediately instead of burning
        // retries; siblings keep syncing (feature-gating §9).
        final currencyRejected =
            result?.error?.code.startsWith('currency_') == true;
        final limitRejected = const {
          'LIMIT_EXCEEDED',
          'subscription_read_only',
          'vehicle_read_only',
        }.contains(result?.error?.code);
        final tripRejected =
            row.entityType == OutboxEntityType.trip && result?.error != null;
        if (tripRejected) {
          await (_db.update(_db.tripRecords)..where(
                (trip) =>
                    trip.id.equals(row.entityId) & trip.userId.equals(userId),
              ))
              .write(const TripRecordsCompanion(syncStatus: Value('rejected')));
        }
        await (_db.update(
          _db.outboxEntries,
        )..where((r) => r.id.equals(row.id))).write(
          OutboxEntriesCompanion(
            attemptCount: limitRejected || currencyRejected
                ? Value(row.attemptCount)
                : Value(row.attemptCount + 1),
            lastError: Value(reason),
            parked: Value(limitRejected || currencyRejected || tripRejected),
            errorCode: Value(result?.error?.code),
            errorDetails: Value(jsonEncode(result?.error?.details ?? {})),
          ),
        );
      }
      for (final row in rows) {
        final error = byEntityId[row.entityId]?.error;
        if (row.entityType != OutboxEntityType.fuelType ||
            error?.code != 'name_taken') {
          continue;
        }
        final existing = error!.details['existing_fuel_type'];
        final original = jsonDecode(row.payload) as Map<String, dynamic>;
        if (existing is! Map ||
            existing['id'] is! String ||
            existing['id'] == row.entityId ||
            (existing['name'] as String?)?.toLowerCase() !=
                (original['name'] as String?)?.toLowerCase() ||
            existing['kind'] != original['kind'] ||
            existing['unit'] != original['unit']) {
          continue;
        }
        final canonicalId = existing['id'] as String;
        await _db.transaction(() async {
          final canonical = await (_db.select(
            _db.fuelTypeRecords,
          )..where((r) => r.id.equals(canonicalId))).getSingleOrNull();
          if (canonical == null) {
            await (_db.update(_db.fuelTypeRecords)..where(
                  (r) => r.id.equals(row.entityId) & r.userId.equals(userId),
                ))
                .write(FuelTypeRecordsCompanion(id: Value(canonicalId)));
          } else {
            await (_db.delete(_db.fuelTypeRecords)..where(
                  (r) => r.id.equals(row.entityId) & r.userId.equals(userId),
                ))
                .go();
          }
          await (_db.update(_db.fuelLogRecords)..where(
                (r) =>
                    r.fuelTypeId.equals(row.entityId) & r.userId.equals(userId),
              ))
              .write(FuelLogRecordsCompanion(fuelTypeId: Value(canonicalId)));
          final queued = await (_db.select(
            _db.outboxEntries,
          )..where((r) => r.userId.equals(userId))).get();
          for (final entry in queued) {
            final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
            if (entry.id != row.id &&
                entry.entityType == OutboxEntityType.fuelType &&
                entry.entityId == row.entityId) {
              payload['id'] = canonicalId;
              await (_db.update(
                _db.outboxEntries,
              )..where((r) => r.id.equals(entry.id))).write(
                OutboxEntriesCompanion(
                  entityId: Value(canonicalId),
                  payload: Value(jsonEncode(payload)),
                ),
              );
            }
            if (entry.entityType == OutboxEntityType.fuelLog &&
                payload['fuel_type_id'] == row.entityId) {
              payload['fuel_type_id'] = canonicalId;
              await (_db.update(
                _db.outboxEntries,
              )..where((r) => r.id.equals(entry.id))).write(
                OutboxEntriesCompanion(
                  payload: Value(jsonEncode(payload)),
                  attemptCount: const Value(0),
                ),
              );
              attempted.remove(entry.id);
            }
          }
          await (_db.delete(
            _db.outboxEntries,
          )..where((r) => r.id.equals(row.id))).go();
        });
      }
    }
  }

  /// Requeue rows parked by a `LIMIT_EXCEEDED` rejection — called after
  /// a fresh license arrives so an upgraded plan retries them
  /// (feature-gating §9, "requeue after upgrade").
  Future<void> requeueParked(String userId) {
    return (_db.update(_db.outboxEntries)..where(
          (row) =>
              row.userId.equals(userId) &
              row.parked.equals(true) &
              (row.errorCode.isNull() |
                  row.errorCode.isIn(const [
                    'LIMIT_EXCEEDED',
                    'subscription_read_only',
                    'vehicle_read_only',
                  ])),
        ))
        .write(const OutboxEntriesCompanion(parked: Value(false)));
  }

  Future<int> _uploadPendingMedia(String userId) async {
    var linked = 0;
    linked += await _flushVehiclePhotos(userId);
    linked += await _flushServiceReceipts(userId);
    linked += await _flushExpenseReceipts(userId);
    linked += await _flushDocuments(userId);
    return linked;
  }

  Future<int> _flushVehiclePhotos(String userId) async {
    final rows =
        await (_db.select(_db.vehicleRecords)..where(
              (row) =>
                  row.userId.equals(userId) &
                  row.photoLocalPath.isNotNull() &
                  row.photoMediaId.isNull(),
            ))
            .get();
    var linked = 0;
    for (final row in rows) {
      if (_pausedForAccountChange) return linked;
      final media = await _uploadFile(
        file: File(row.photoLocalPath!),
        purpose: MediaPurpose.vehiclePhoto,
        vehicleId: row.id,
      );
      if (media == null) continue;
      await (_db.update(_db.vehicleRecords)..where((r) => r.id.equals(row.id)))
          .write(VehicleRecordsCompanion(photoMediaId: Value(media)));
      final refreshed = await (_db.select(
        _db.vehicleRecords,
      )..where((r) => r.id.equals(row.id))).getSingle();
      await _enqueueVehicleUpsert(refreshed, userId);
      linked++;
    }
    return linked;
  }

  Future<int> _flushServiceReceipts(String userId) async {
    final rows =
        await (_db.select(_db.serviceRecordRows)..where(
              (row) =>
                  (row.createdBy.equals(userId) |
                      row.vehicleId.isInQuery(
                        _db.selectOnly(_db.vehicleRecords)
                          ..addColumns([_db.vehicleRecords.id])
                          ..where(_db.vehicleRecords.userId.equals(userId)),
                      )) &
                  row.receiptLocalPath.isNotNull() &
                  row.receiptMediaId.isNull(),
            ))
            .get();
    var linked = 0;
    for (final row in rows) {
      if (_pausedForAccountChange) return linked;
      if (!await _canUploadRecord('service_record', row.id)) {
        continue;
      }
      final media = await _uploadFile(
        file: File(row.receiptLocalPath!),
        purpose: MediaPurpose.serviceReceipt,
        vehicleId: row.vehicleId,
      );
      if (media == null) continue;
      await _db.transaction(() async {
        final changed = await (_db.update(_db.serviceRecordRows)
              ..where(
                (r) =>
                    r.id.equals(row.id) &
                    r.receiptLocalPath.equals(row.receiptLocalPath!) &
                    r.receiptMediaId.isNull(),
              ))
            .write(ServiceRecordRowsCompanion(receiptMediaId: Value(media)));
        if (changed == 0) return;
        final refreshed = await (_db.select(
          _db.serviceRecordRows,
        )..where((r) => r.id.equals(row.id))).getSingle();
        await _enqueueServiceRecordUpsert(refreshed, userId);
        linked++;
      });
    }
    return linked;
  }

  Future<int> _flushExpenseReceipts(String userId) async {
    final rows =
        await (_db.select(_db.expenseRecords)..where(
              (row) =>
                  (row.createdBy.equals(userId) |
                      row.vehicleId.isInQuery(
                        _db.selectOnly(_db.vehicleRecords)
                          ..addColumns([_db.vehicleRecords.id])
                          ..where(_db.vehicleRecords.userId.equals(userId)),
                      )) &
                  row.receiptLocalPath.isNotNull() &
                  row.receiptMediaId.isNull(),
            ))
            .get();
    var linked = 0;
    for (final row in rows) {
      if (_pausedForAccountChange) return linked;
      if (!await _canUploadRecord('expense', row.id)) {
        continue;
      }
      final media = await _uploadFile(
        file: File(row.receiptLocalPath!),
        purpose: MediaPurpose.expenseReceipt,
        vehicleId: row.vehicleId,
      );
      if (media == null) continue;
      await _db.transaction(() async {
        final changed = await (_db.update(_db.expenseRecords)
              ..where(
                (r) =>
                    r.id.equals(row.id) &
                    r.receiptLocalPath.equals(row.receiptLocalPath!) &
                    r.receiptMediaId.isNull(),
              ))
            .write(ExpenseRecordsCompanion(receiptMediaId: Value(media)));
        if (changed == 0) return;
        final refreshed = await (_db.select(
          _db.expenseRecords,
        )..where((r) => r.id.equals(row.id))).getSingle();
        await _enqueueExpenseUpsert(refreshed, userId);
        linked++;
      });
    }
    return linked;
  }

  Future<int> _flushDocuments(String userId) async {
    final rows =
        await (_db.select(_db.documentRecords)..where(
              (row) =>
                  (row.createdBy.equals(userId) |
                      row.vehicleId.isInQuery(
                        _db.selectOnly(_db.vehicleRecords)
                          ..addColumns([_db.vehicleRecords.id])
                          ..where(_db.vehicleRecords.userId.equals(userId)),
                      )) &
                  row.localFilePath.isNotNull() &
                  row.mediaId.isNull(),
            ))
            .get();
    var linked = 0;
    for (final row in rows) {
      if (_pausedForAccountChange) return linked;
      if (!await _canUploadRecord('document', row.id)) {
        continue;
      }
      final media = await _uploadFile(
        file: File(row.localFilePath!),
        purpose: MediaPurpose.document,
        vehicleId: row.vehicleId,
      );
      if (media == null) continue;
      await _db.transaction(() async {
        // A replacement or deletion may have completed while the file uploaded.
        final changed = await (_db.update(_db.documentRecords)
              ..where((r) => r.id.equals(row.id) &
                  r.localFilePath.equals(row.localFilePath!) &
                  r.mediaId.isNull()))
            .write(DocumentRecordsCompanion(mediaId: Value(media)));
        if (changed == 0) return;
        final refreshed = await (_db.select(
          _db.documentRecords,
        )..where((r) => r.id.equals(row.id))).getSingle();
        await _enqueueDocumentUpsert(refreshed, userId);
        linked++;
      });
    }
    return linked;
  }

  Future<bool> _canUploadRecord(String kind, String id) async {
    final conflict =
        await (_db.select(_db.outboxEntries)..where(
              (r) =>
                  r.entityType.equals(kind) &
                  r.entityId.equals(id) &
                  r.parked.equals(true) &
                  r.errorCode.like('currency_%'),
            ))
            .get();
    if (conflict.isNotEmpty) return false;
    final row = await (_db.select(
      _db.appMeta,
    )..where((r) => r.key.equals('org_record:$kind:$id'))).getSingleOrNull();
    if (row?.value == null) return true;
    final meta = jsonDecode(row!.value!) as Map<String, dynamic>;
    return meta['admin_corrected_by'] == null && meta['source_id'] == null;
  }

  Future<String?> _uploadFile({
    required File file,
    required MediaPurpose purpose,
    required String vehicleId,
  }) async {
    if (!file.existsSync()) return null;
    try {
      final media = await _mediaApi.upload(
        id: _uuid.v5(
          Namespace.url.value,
          '$vehicleId:${purpose.storage}:${file.path}',
        ),
        file: file,
        purpose: purpose,
        vehicleId: vehicleId,
      );
      await (_db.delete(
        _db.appMeta,
      )..where((r) => r.key.equals('media_error:${file.path}'))).go();
      return media.id;
    } on ApiError catch (error) {
      // Connectivity problems abort the whole drain; permanent rejects
      // (too large, validation) are skipped until the file changes.
      if (error.code == 'network') rethrow;
      await _db
          .into(_db.appMeta)
          .insertOnConflictUpdate(
            AppMetaCompanion.insert(
              key: 'media_error:${file.path}',
              value: Value(error.code),
            ),
          );
      return null;
    }
  }

  Future<void> _enqueueVehicleUpsert(VehicleRecord row, String userId) {
    return _outbox.enqueue(
      userId: userId,
      entityType: OutboxEntityType.vehicle,
      entityId: row.id,
      op: OutboxOp.upsert,
      payload: _vehicleWriteJson(row),
    );
  }

  Future<void> _enqueueServiceRecordUpsert(
    ServiceRecordRow row,
    String userId,
  ) async {
    final lines = await (_db.select(
      _db.serviceLineRecords,
    )..where((item) => item.serviceRecordId.equals(row.id))).get();
    final parts = await (_db.select(
      _db.servicePartRecords,
    )..where((part) => part.serviceRecordId.equals(row.id))).get();
    return _outbox.enqueue(
      userId: userId,
      entityType: OutboxEntityType.serviceRecord,
      entityId: row.id,
      op: OutboxOp.upsert,
      payload: _serviceRecordWriteJson(row, lines, parts),
    );
  }

  Future<void> _enqueueExpenseUpsert(ExpenseRecord row, String userId) async {
    final parts = await (_db.select(
      _db.expensePartRecords,
    )..where((part) => part.expenseId.equals(row.id))).get();
    return _outbox.enqueue(
      userId: userId,
      entityType: OutboxEntityType.expense,
      entityId: row.id,
      op: OutboxOp.upsert,
      payload: _expenseWriteJson(row, parts),
    );
  }

  Future<void> _enqueueDocumentUpsert(DocumentRecord row, String userId) {
    return _outbox.enqueue(
      userId: userId,
      entityType: OutboxEntityType.document,
      entityId: row.id,
      op: OutboxOp.upsert,
      payload: _documentWriteJson(row),
    );
  }

  Future<bool> _pullAll(String userId) async {
    var archivedVehicle = false;
    var cursor = await _readCursor(userId);
    const maxPages = 100;
    for (var page = 0; page < maxPages; page++) {
      if (_pausedForAccountChange) return archivedVehicle;
      final pulled = await _api.pull(cursor);
      if (pulled.changes.isNotEmpty) {
        await _db.transaction(() async {
          for (final change in pulled.changes) {
            try {
              await _applier.apply(change, userId: userId);
              archivedVehicle |=
                  change.entityType == OutboxEntityType.vehicle &&
                  change.op == SyncChangeOp.archive;
            } catch (_) {
              if (_outbox.derivesExpenses) rethrow;
              // One malformed change must not roll back the whole page or
              // permanently stall the cursor; skip it and keep the rest.
            }
          }
        });
      }
      await _writeCursor(userId, pulled.cursor);
      if (pulled.changes.isEmpty || pulled.cursor == cursor) {
        await _writeMeta('garage_loaded:$userId', 'true');
        return archivedVehicle;
      }
      cursor = pulled.cursor;
    }
    throw const ApiError(
      code: 'server',
      message: 'Vehicle sync has more pages. Retry to continue.',
    );
  }

  Future<String> _readCursor(String userId) async {
    final key = 'sync_cursor:$userId';
    final row = await (_db.select(
      _db.appMeta,
    )..where((m) => m.key.equals(key))).getSingleOrNull();
    return row?.value ?? '';
  }

  Future<void> _writeCursor(String userId, String cursor) {
    return _writeMeta('sync_cursor:$userId', cursor);
  }

  Future<void> _writeMeta(String key, String? value) async {
    final existing = await (_db.select(
      _db.appMeta,
    )..where((m) => m.key.equals(key))).getSingleOrNull();
    if (existing != null) {
      await (_db.update(_db.appMeta)..where((m) => m.id.equals(existing.id)))
          .write(AppMetaCompanion(value: Value(value)));
    } else {
      await _db
          .into(_db.appMeta)
          .insert(AppMetaCompanion.insert(key: key, value: Value(value)));
    }
  }

  Map<String, dynamic> _vehicleWriteJson(VehicleRecord row) => {
    'id': row.id,
    'name': row.name,
    'nickname': row.nickname,
    'make': row.make,
    'model': row.model,
    'year': row.year,
    'license_plate': row.licensePlate,
    'vin': row.vin,
    'color': row.color,
    'fuel_type': row.fuelType,
    'mileage': row.mileage,
    'mileage_unit': row.mileageUnit,
    'purchase_date': row.purchaseDate?.toIso8601String().split('T').first,
    'purchase_price': row.purchasePrice,
    'purchase_currency': row.purchaseCurrency,
    'photo_media_id': row.photoMediaId,
  };

  Map<String, dynamic> _serviceRecordWriteJson(
    ServiceRecordRow row,
    List<ServiceLineRecord> lines,
    List<ServicePartRecord> parts,
  ) => {
    'id': row.id,
    'serviced_on': row.servicedOn.toIso8601String().split('T').first,
    'odometer': row.odometer,
    'total_cost': row.totalCost,
    'currency': row.currency,
    'workshop_name': row.workshopName,
    'notes': row.notes,
    'title': row.title,
    'receipt_media_id': row.receiptMediaId,
    'items': lines
        .map(
          (line) => {
            'id': line.id,
            'plan_item_id': line.planItemId,
            'name': line.name,
            'line_cost': line.lineCost,
          },
        )
        .toList(),
    'parts': parts
        .map(
          (part) => {'id': part.id, 'part_id': part.partId, 'name': part.name},
        )
        .toList(),
  };

  Map<String, dynamic> _expenseWriteJson(
    ExpenseRecord row,
    List<ExpensePartRecord> parts,
  ) => {
    'id': row.id,
    'vehicle_id': row.vehicleId,
    'category': row.category,
    'amount': row.amount,
    'currency': row.currency,
    'incurred_on': row.incurredOn.toIso8601String().split('T').first,
    'notes': row.notes,
    'receipt_media_id': row.receiptMediaId,
    'parts': parts
        .map(
          (part) => {'id': part.id, 'part_id': part.partId, 'name': part.name},
        )
        .toList(),
  };

  Map<String, dynamic> _documentWriteJson(DocumentRecord row) => {
    'id': row.id,
    'vehicle_id': row.vehicleId,
    'links': jsonDecode(row.linksJson),
    'name': row.name,
    'category': row.category,
    'notes': row.notes,
    'expires_on': row.expiresOn?.toIso8601String().split('T').first,
    'media_id': row.mediaId,
  };

  void _emit(SyncState newState) {
    _state = newState;
    if (!_states.isClosed) _states.add(newState);
  }

  void dispose() {
    _timer?.cancel();
    _states.close();
  }
}
