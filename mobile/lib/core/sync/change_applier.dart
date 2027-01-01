import '../database/document_links.dart';
import 'dart:convert';
import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'outbox_models.dart';
import 'archived_vehicle_cleanup.dart';
import 'sync_api.dart';

/// Applies one pulled server change to the local Drift tables.
///
/// Conflict rules (mobile/AGENTS.md):
/// - Vehicle mileage: max(local, remote), never decrease.
/// - Archive wins over any later edit of the same entity.
/// - Otherwise last-write-wins by remote timestamp vs local updatedAt.
class ChangeApplier {
  ChangeApplier(this._db, {this.authoritative = false});

  final bool authoritative;

  final AppDatabase _db;

  Future<void> apply(SyncChange change, {required String userId}) async {
    if (!authoritative && change.entityType == OutboxEntityType.vehicle &&
        change.op == SyncChangeOp.archive) {
      await removeArchivedVehicleDetails(
        _db, vehicleId: change.entityId, userId: userId,
        archivedAt: _dt(change.payload['archived_at']) ?? change.serverTs,
      );
      return;
    }
    // A pull must not overwrite the local amount behind a recoverable conflict.
    final conflicts =
        await (_db.select(_db.outboxEntries)..where(
              (r) =>
                  r.userId.equals(userId) &
                  r.parked.equals(true) &
                  r.errorCode.like('currency_%'),
            ))
            .get();
    final blockedIds = conflicts.map((r) => r.entityId).toSet();
    if (blockedIds.contains(change.entityId) ||
        blockedIds.contains(change.payload['source_id'])) {
      return;
    }
    if (change.entityType == 'expense' && blockedIds.isNotEmpty) {
      final linked =
          await (_db.select(_db.outboxEntries)..where(
                (r) =>
                    r.userId.equals(userId) &
                    r.entityId.equals(change.entityId),
              ))
              .get();
      if (linked.any(
        (r) => blockedIds.contains(
          (jsonDecode(r.payload)
              as Map<String, dynamic>)['_currency_parent_id'],
        ),
      )) {
        return;
      }
    }
    switch (change.entityType) {
      case OutboxEntityType.trip:
        await _applyTrip(change, userId);
      case OutboxEntityType.vehicle:
        await _applyVehicle(change, userId);
      case OutboxEntityType.planItem:
        await _applyPlanItem(change, userId);
      case OutboxEntityType.serviceRecord:
        await _applyServiceRecord(change);
      case OutboxEntityType.part:
        await _applyPart(change, userId);
      case OutboxEntityType.fuelType:
        await _applyFuelType(change, userId);
      case OutboxEntityType.fuelLog:
        await _applyFuelLog(change, userId);
      case OutboxEntityType.expense:
        await _applyExpense(change);
      case OutboxEntityType.notification:
        await _applyNotification(change, userId);
      case OutboxEntityType.document:
        await _applyDocument(change);
      case OutboxEntityType.vehicleShare:
        await _applyVehicleShare(change, userId);
      case OutboxEntityType.warranty:
        await _applyWarranty(change);
      case OutboxEntityType.handoverReceipt:
        await _applyHandoverReceipt(change);
      default:
        // media / user have no local tables yet; nothing to apply.
        break;
    }
  }

  Future<void> _applyTrip(SyncChange change, String userId) async {
    final id = change.entityId;
    if (change.op == SyncChangeOp.delete || change.payload['voided_at'] != null) {
      final own = await (_db.select(_db.tripRecords)
        ..where((row) => row.id.equals(id) & row.userId.equals(userId))).getSingleOrNull();
      if (own != null) {
        await (_db.delete(_db.tripGpsPoints)..where((row) => row.tripId.equals(id))).go();
        await (_db.delete(_db.tripGpsJobs)..where((row) => row.tripId.equals(id))).go();
      }
    }
    if (change.op == SyncChangeOp.delete) {
      await (_db.delete(
        _db.tripRecords,
      )..where((row) => row.id.equals(id) & row.userId.equals(userId))).go();
      return;
    }
    final data = change.payload;
    if (data['created_by'] != userId) return;
    await _db
        .into(_db.tripRecords)
        .insertOnConflictUpdate(
          TripRecordsCompanion.insert(
            id: id,
            userId: userId,
            vehicleId: data['vehicle_id'] as String,
            origin: Value(data['origin'] as String?),
            driverLabel: Value(data['driver_label'] as String?),
            note: Value(data['note'] as String?),
            destination: data['destination'] as String,
            purpose: data['purpose'] as String,
            billable: Value(data['billable'] as bool?),
            startedAt: DateTime.parse(data['started_at'] as String),
            endedAt: Value(DateTime.parse(data['ended_at'] as String)),
            startOdometer: (data['start_odometer'] as num).toDouble(),
            endOdometer: Value((data['end_odometer'] as num).toDouble()),
            odometerUnit: data['odometer_unit'] as String,
            revision: Value(data['revision'] as int? ?? 1),
            routeRunId: Value(data['route_run_id'] as String?),
            routeRunRevision: Value(data['route_run_revision'] as int?),
            expenseLinks: Value(jsonEncode(data['expense_links'] ?? [])),
            voidedAt: Value(_dt(data['voided_at'])),
            syncStatus: 'synced',
          ),
        );
  }

  Future<void> _applyVehicle(SyncChange change, String userId) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    final existing = await (_db.select(
      _db.vehicleRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    final remoteMileage = _dbl(payload['mileage']) ?? existing?.mileage ?? 0;
    final effectiveMileage = authoritative || existing == null
        ? remoteMileage
        : (existing.mileage > remoteMileage ? existing.mileage : remoteMileage);

    if (change.op == SyncChangeOp.archive) {
      if (existing == null) return;
      await (_db.update(
        _db.vehicleRecords,
      )..where((row) => row.id.equals(id))).write(
        VehicleRecordsCompanion(
          archived: const Value(true),
          archivedAt: Value(_dt(payload['archived_at']) ?? change.serverTs),
          mileage: Value(effectiveMileage),
          updatedAt: Value(change.serverTs),
        ),
      );
      return;
    }
    if (change.op == SyncChangeOp.delete) return;

    if (existing != null && existing.archived) return;
    final remoteUpdatedAt = _dt(payload['updated_at']) ?? change.serverTs;
    if (!authoritative &&
        existing != null &&
        !remoteUpdatedAt.isAfter(existing.updatedAt)) {
      if (remoteMileage > existing.mileage) {
        await (_db.update(
          _db.vehicleRecords,
        )..where((row) => row.id.equals(id))).write(
          VehicleRecordsCompanion(
            mileage: Value(remoteMileage),
            updatedAt: Value(remoteUpdatedAt),
          ),
        );
      }
      return;
    }

    if (existing == null) {
      final companion = VehicleRecordsCompanion.insert(
        id: id,
        userId: _str(payload['user_id'], fallback: userId),
        name: _str(payload['name']),
        nickname: Value(_strN(payload['nickname'])),
        make: _str(payload['make']),
        model: _str(payload['model']),
        year: _int(payload['year']) ?? 1900,
        licensePlate: _str(payload['license_plate'], fallback: ''),
        vin: Value(_strN(payload['vin'])),
        color: Value(_strN(payload['color'])),
        fuelType: _str(payload['fuel_type'], fallback: 'petrol'),
        mileage: effectiveMileage,
        mileageUnit: Value(_str(payload['mileage_unit'], fallback: 'mi')),
        purchaseDate: Value(_dateN(payload['purchase_date'])),
        purchasePrice: Value(_dbl(payload['purchase_price'])),
        purchaseCurrency: Value(
          _str(payload['purchase_currency'], fallback: 'MMK'),
        ),
        photoMediaId: Value(_strN(payload['photo_media_id'])),
        transferLimitExempt: Value(
          payload['transfer_limit_exempt'] as bool? ?? false,
        ),
        archived: Value(payload['archived'] as bool? ?? false),
        archivedAt: Value(_dt(payload['archived_at'])),
        updatedAt: remoteUpdatedAt,
        createdAt: change.serverTs,
      );
      await _db.into(_db.vehicleRecords).insertOnConflictUpdate(companion);
      await _stampVehicleFromShare(id, userId);
      return;
    }

    // Merge: overlay only the keys the payload actually carries. Mileage
    // fan-out payloads are partial ({id, name, mileage}) and must not wipe
    // identity fields or reassign ownership on the pulling device.
    await (_db.update(
      _db.vehicleRecords,
    )..where((row) => row.id.equals(id))).write(
      VehicleRecordsCompanion(
        userId: payload.containsKey('user_id')
            ? Value(_str(payload['user_id'], fallback: existing.userId))
            : const Value.absent(),
        name: payload.containsKey('name')
            ? Value(_str(payload['name'], fallback: existing.name))
            : const Value.absent(),
        nickname: payload.containsKey('nickname')
            ? Value(_strN(payload['nickname']))
            : const Value.absent(),
        make: payload.containsKey('make')
            ? Value(_str(payload['make'], fallback: existing.make))
            : const Value.absent(),
        model: payload.containsKey('model')
            ? Value(_str(payload['model'], fallback: existing.model))
            : const Value.absent(),
        year: payload.containsKey('year')
            ? Value(_int(payload['year']) ?? existing.year)
            : const Value.absent(),
        licensePlate: payload.containsKey('license_plate')
            ? Value(
                _str(payload['license_plate'], fallback: existing.licensePlate),
              )
            : const Value.absent(),
        vin: payload.containsKey('vin')
            ? Value(_strN(payload['vin']))
            : const Value.absent(),
        color: payload.containsKey('color')
            ? Value(_strN(payload['color']))
            : const Value.absent(),
        fuelType: payload.containsKey('fuel_type')
            ? Value(_str(payload['fuel_type'], fallback: existing.fuelType))
            : const Value.absent(),
        mileageUnit: payload.containsKey('mileage_unit')
            ? Value(
                _str(payload['mileage_unit'], fallback: existing.mileageUnit),
              )
            : const Value.absent(),
        purchaseDate: payload.containsKey('purchase_date')
            ? Value(_dateN(payload['purchase_date']))
            : const Value.absent(),
        purchaseCurrency: payload.containsKey('purchase_currency')
            ? Value(
                _str(
                  payload['purchase_currency'],
                  fallback: existing.purchaseCurrency,
                ),
              )
            : const Value.absent(),
        purchasePrice: payload.containsKey('purchase_price')
            ? Value(_dbl(payload['purchase_price']))
            : const Value.absent(),
        photoMediaId: payload.containsKey('photo_media_id')
            ? Value(_strN(payload['photo_media_id']) ?? existing.photoMediaId)
            : const Value.absent(),
        mileage: Value(effectiveMileage),
        updatedAt: Value(remoteUpdatedAt),
      ),
    );
  }

  Future<void> _applyPlanItem(SyncChange change, String userId) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    if (change.op == SyncChangeOp.delete) {
      await (_db.delete(
        _db.planItemRecords,
      )..where((row) => row.id.equals(id))).go();
      return;
    }
    final pendingRemoval = await (_db.select(_db.outboxEntries)
          ..where((row) =>
              row.userId.equals(userId) &
              row.entityType.equals(OutboxEntityType.planItem) &
              row.entityId.equals(id) &
              row.op.equals(OutboxOp.delete.storage) &
              row.parked.equals(false))
          ..limit(1))
        .getSingleOrNull();
    if (pendingRemoval != null) return;
    final existing = await (_db.select(
      _db.planItemRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (!_isWritable(change, existing?.updatedAt)) return;

    await _db
        .into(_db.planItemRecords)
        .insertOnConflictUpdate(
          PlanItemRecordsCompanion.insert(
            id: id,
            vehicleId: _str(
              payload['vehicle_id'],
              fallback: existing?.vehicleId ?? '',
            ),
            name: _str(payload['name']),
            baselineDueOn: Value(_dateN(payload['baseline_due_on'])),
            baselineDueMileage: Value(
              (payload['baseline_due_mileage'] as num?)?.toDouble(),
            ),
            baselineEnabled: Value(
              payload['baseline_enabled'] as bool? ?? true,
            ),
            manualOn: Value(_dateN(payload['manual_on'])),
            manualServiceId: Value(payload['manual_service_id'] as String?),
            timeCount: Value(_int(payload['time_count'])),
            timeUnit: Value(payload['time_unit'] as String?),
            warningDays: Value(_int(payload['warning_days'])),
            warningDistance: Value(
              (payload['warning_distance'] as num?)?.toDouble(),
            ),
            intervalDays: Value(_int(payload['interval_days'])),
            intervalDistance: Value(_dbl(payload['interval_distance'])),
            nextDueMileage: Value(_dbl(payload['next_due_mileage'])),
            nextDueOn: Value(_dateN(payload['next_due_on'])),
            enabled: Value(
              payload['enabled'] as bool? ?? existing?.enabled ?? true,
            ),
            initialServiceRequired: Value(
              payload['initial_service_required'] as bool? ??
                  existing?.initialServiceRequired ??
                  false,
            ),
            notes: Value(_strN(payload['notes'])),
            catalogKey: Value(_strN(payload['catalog_key'])),
            createdBy: Value(
              _strN(payload['created_by']) ?? existing?.createdBy,
            ),
            updatedAt: change.serverTs,
            createdAt: existing?.createdAt ?? change.serverTs,
          ),
        );
  }

  Future<void> _applyWarranty(SyncChange change) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    if (change.op == SyncChangeOp.delete) {
      await (_db.delete(
        _db.warrantyRecords,
      )..where((row) => row.id.equals(id))).go();
      return;
    }
    final existing = await (_db.select(
      _db.warrantyRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (!_isWritable(change, existing?.updatedAt)) return;
    final terms = payload['terms'];
    await _db
        .into(_db.warrantyRecords)
        .insertOnConflictUpdate(
          WarrantyRecordsCompanion.insert(
            id: id,
            vehicleId: _str(
              payload['vehicle_id'],
              fallback: existing?.vehicleId ?? '',
            ),
            saleDate: Value(_dateN(payload['sale_date'])),
            saleMileageKm: Value(_dbl(payload['sale_mileage_km'])),
            status: Value(_str(payload['status'], fallback: 'active')),
            termsJson: Value(
              terms is Map ? jsonEncode(terms) : _str(terms, fallback: '{}'),
            ),
            updatedAt: change.serverTs,
            createdAt: existing?.createdAt ?? change.serverTs,
          ),
        );
  }

  Future<void> _applyHandoverReceipt(SyncChange change) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    if (change.op == SyncChangeOp.delete) {
      await (_db.delete(
        _db.handoverReceiptRecords,
      )..where((row) => row.id.equals(id))).go();
      return;
    }
    final existing = await (_db.select(
      _db.handoverReceiptRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (!_isWritable(change, existing?.updatedAt)) return;
    final planItemIds = payload['plan_item_ids'];
    await _db
        .into(_db.handoverReceiptRecords)
        .insertOnConflictUpdate(
          HandoverReceiptRecordsCompanion.insert(
            id: id,
            vehicleId: _str(
              payload['vehicle_id'],
              fallback: existing?.vehicleId ?? '',
            ),
            buyerUserId: _str(
              payload['buyer_user_id'],
              fallback: existing?.buyerUserId ?? '',
            ),
            transferredVehicleId: Value(
              _strN(payload['transferred_vehicle_id']) ??
                  existing?.transferredVehicleId,
            ),
            saleDate: Value(_dateN(payload['sale_date'])),
            currentMileageKm: Value(_dbl(payload['current_mileage_km'])),
            planItemIdsJson: Value(
              planItemIds is List
                  ? jsonEncode(planItemIds)
                  : existing?.planItemIdsJson ?? '[]',
            ),
            warrantyInstanceId: Value(
              _strN(payload['warranty_instance_id']) ??
                  existing?.warrantyInstanceId,
            ),
            status: Value(_str(payload['status'], fallback: 'completed')),
            completedAt: Value(_dt(payload['completed_at'])),
            updatedAt: change.serverTs,
            createdAt: existing?.createdAt ?? change.serverTs,
          ),
        );
  }

  Future<void> _applyServiceRecord(SyncChange change) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    if (change.op == SyncChangeOp.delete) {
      await detachDocumentLinks(_db, 'service_record', id);
      await (_db.delete(
        _db.serviceLineRecords,
      )..where((row) => row.serviceRecordId.equals(id))).go();
      await (_db.delete(
        _db.servicePartRecords,
      )..where((row) => row.serviceRecordId.equals(id))).go();
      await (_db.delete(
        _db.serviceRecordRows,
      )..where((row) => row.id.equals(id))).go();
      return;
    }
    final existing = await (_db.select(
      _db.serviceRecordRows,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (!_isWritable(change, existing?.updatedAt)) return;

    final items = _list(payload['items']);
    final parts = _list(payload['parts']);
    final derivedTitle = items.map((item) => _str(item['name'])).join(', ');

    await _db
        .into(_db.serviceRecordRows)
        .insertOnConflictUpdate(
          ServiceRecordRowsCompanion.insert(
            id: id,
            isReading: Value(
              payload['is_reading'] as bool? ?? existing?.isReading ?? false,
            ),
            vehicleId: _str(
              payload['vehicle_id'],
              fallback: existing?.vehicleId ?? '',
            ),
            title: _str(
              payload['title'],
              fallback: existing?.title ?? derivedTitle,
            ),
            servicedOn: _date(payload['serviced_on']),
            odometer: Value(_dbl(payload['odometer'])),
            totalCost: _dbl(payload['total_cost']) ?? 0,
            currency: Value(_str(payload['currency'], fallback: 'MMK')),
            workshopName: Value(_strN(payload['workshop_name'])),
            notes: Value(_strN(payload['notes'])),
            receiptLocalPath: Value(existing?.receiptLocalPath),
            receiptMediaId: Value(
              _strN(payload['receipt_media_id']) ?? existing?.receiptMediaId,
            ),
            createdBy: Value(
              _strN(payload['created_by']) ?? existing?.createdBy,
            ),
            updatedAt: change.serverTs,
            createdAt: existing?.createdAt ?? change.serverTs,
          ),
        );

    await (_db.delete(
      _db.serviceLineRecords,
    )..where((row) => row.serviceRecordId.equals(id))).go();
    await (_db.delete(
      _db.servicePartRecords,
    )..where((row) => row.serviceRecordId.equals(id))).go();
    for (final item in items) {
      await _db
          .into(_db.serviceLineRecords)
          .insertOnConflictUpdate(
            ServiceLineRecordsCompanion.insert(
              id: _str(
                item['id'],
                fallback: _uuidLike(id, items.indexOf(item)),
              ),
              serviceRecordId: id,
              planItemId: Value(_strN(item['plan_item_id'])),
              name: _str(item['name']),
              lineCost: Value(_dbl(item['line_cost'])),
            ),
          );
    }
    for (final part in parts) {
      await _db
          .into(_db.servicePartRecords)
          .insertOnConflictUpdate(
            ServicePartRecordsCompanion.insert(
              id: _str(
                part['id'],
                fallback: _uuidLike('$id-parts', parts.indexOf(part)),
              ),
              serviceRecordId: id,
              partId: _str(part['part_id']),
              name: _str(part['name']),
            ),
          );
    }
  }

  Future<void> _applyPart(SyncChange change, String userId) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    if (change.op == SyncChangeOp.delete) {
      await (_db.delete(
        _db.partRecords,
      )..where((row) => row.id.equals(id))).go();
      return;
    }
    final existing = await (_db.select(
      _db.partRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (!_isWritable(change, existing?.updatedAt)) return;

    await _db
        .into(_db.partRecords)
        .insertOnConflictUpdate(
          PartRecordsCompanion.insert(
            id: id,
            userId: _str(
              payload['user_id'],
              fallback: existing?.userId ?? userId,
            ),
            vehicleId: _str(
              payload['vehicle_id'],
              fallback: existing?.vehicleId ?? '',
            ),
            name: _str(payload['name']),
            brand: Value(_strN(payload['brand'])),
            partNumber: Value(_strN(payload['part_number'])),
            notes: Value(_strN(payload['notes'])),
            createdBy: Value(
              _strN(payload['created_by']) ?? existing?.createdBy,
            ),
            updatedAt: change.serverTs,
            createdAt: existing?.createdAt ?? change.serverTs,
          ),
        );
  }

  Future<void> _applyFuelType(SyncChange change, String userId) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    if (change.op == SyncChangeOp.delete) {
      await (_db.delete(
        _db.fuelTypeRecords,
      )..where((row) => row.id.equals(id))).go();
      return;
    }
    final existing = await (_db.select(
      _db.fuelTypeRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (!_isWritable(change, existing?.updatedAt)) return;

    await _db
        .into(_db.fuelTypeRecords)
        .insertOnConflictUpdate(
          FuelTypeRecordsCompanion.insert(
            id: id,
            userId: _str(
              payload['user_id'],
              fallback: existing?.userId ?? userId,
            ),
            name: _str(payload['name']),
            kind: _str(payload['kind'], fallback: 'liquid'),
            unit: _str(payload['unit'], fallback: 'L'),
            updatedAt: change.serverTs,
            createdAt: existing?.createdAt ?? change.serverTs,
          ),
        );
    await (_db.delete(
      _db.appMeta,
    )..where((row) => row.key.equals('unpublished_fuel_type:$id'))).go();
  }

  Future<void> _applyFuelLog(SyncChange change, String userId) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    if (change.op == SyncChangeOp.delete) {
      await detachDocumentLinks(_db, 'fuel_log', id);
      await (_db.delete(
        _db.fuelLogRecords,
      )..where((row) => row.id.equals(id))).go();
      return;
    }
    final existing = await (_db.select(
      _db.fuelLogRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (!_isWritable(change, existing?.updatedAt)) return;

    await _db
        .into(_db.fuelLogRecords)
        .insertOnConflictUpdate(
          FuelLogRecordsCompanion.insert(
            id: id,
            userId: _str(
              payload['user_id'],
              fallback: existing?.userId ?? userId,
            ),
            vehicleId: _str(
              payload['vehicle_id'],
              fallback: existing?.vehicleId ?? '',
            ),
            kind: _str(payload['kind'], fallback: 'refuel'),
            fillStatus: Value(
              _str(
                payload['fill_status'],
                fallback: existing?.fillStatus ?? 'unknown',
              ),
            ),
            batteryLevelBefore: Value(
              payload.containsKey('battery_level_before')
                  ? (payload['battery_level_before'] as num?)?.toInt()
                  : existing?.batteryLevelBefore,
            ),
            batteryLevel: Value(
              payload.containsKey('battery_level')
                  ? (payload['battery_level'] as num?)?.toInt()
                  : existing?.batteryLevel,
            ),
            fuelTypeId: _str(payload['fuel_type_id'], fallback: ''),
            fuelTypeName: _str(payload['fuel_type_name']),
            unit: _str(payload['unit'], fallback: 'L'),
            loggedOn: _date(payload['logged_on']),
            amount: _dbl(payload['amount']) ?? 0,
            cost: _dbl(payload['cost']) ?? 0,
            currency: Value(_str(payload['currency'], fallback: 'MMK')),
            odometer: Value(
              payload.containsKey('odometer')
                  ? _dbl(payload['odometer'])
                  : existing?.odometer,
            ),
            updatedAt: change.serverTs,
            createdAt: existing?.createdAt ?? change.serverTs,
          ),
        );
  }

  Future<void> _applyExpense(SyncChange change) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    if (change.op == SyncChangeOp.delete) {
      await detachDocumentLinks(_db, 'expense', id);
      await (_db.delete(
        _db.expensePartRecords,
      )..where((row) => row.expenseId.equals(id))).go();
      await (_db.delete(
        _db.expenseRecords,
      )..where((row) => row.id.equals(id))).go();
      return;
    }
    final existing = await (_db.select(
      _db.expenseRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (!_isWritable(change, existing?.updatedAt)) return;

    await _db
        .into(_db.expenseRecords)
        .insertOnConflictUpdate(
          ExpenseRecordsCompanion.insert(
            id: id,
            vehicleId: _str(
              payload['vehicle_id'],
              fallback: existing?.vehicleId ?? '',
            ),
            category: _str(payload['category'], fallback: 'other'),
            currency: Value(_str(payload['currency'], fallback: 'MMK')),
            amount: _dbl(payload['amount']) ?? 0,
            incurredOn: _date(payload['incurred_on']),
            notes: Value(_strN(payload['notes'])),
            receiptLocalPath: Value(existing?.receiptLocalPath),
            receiptMediaId: Value(
              _strN(payload['receipt_media_id']) ?? existing?.receiptMediaId,
            ),
            createdBy: Value(
              _strN(payload['created_by']) ?? existing?.createdBy,
            ),
            updatedAt: change.serverTs,
            createdAt: existing?.createdAt ?? change.serverTs,
          ),
        );

    await (_db.delete(
      _db.expensePartRecords,
    )..where((row) => row.expenseId.equals(id))).go();
    final parts = _list(payload['parts']);
    for (final part in parts) {
      await _db
          .into(_db.expensePartRecords)
          .insertOnConflictUpdate(
            ExpensePartRecordsCompanion.insert(
              id: _str(
                part['id'],
                fallback: _uuidLike(id, parts.indexOf(part)),
              ),
              expenseId: id,
              partId: _str(part['part_id']),
              name: _str(part['name']),
            ),
          );
    }
  }

  Future<void> _applyNotification(SyncChange change, String userId) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    if (change.op == SyncChangeOp.delete) {
      await (_db.delete(
        _db.notificationRecords,
      )..where((row) => row.id.equals(id))).go();
      return;
    }
    final existing = await (_db.select(
      _db.notificationRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (!_isWritable(change, existing?.updatedAt)) return;

    await _db
        .into(_db.notificationRecords)
        .insertOnConflictUpdate(
          NotificationRecordsCompanion.insert(
            id: id,
            userId: _str(
              payload['user_id'],
              fallback: existing?.userId ?? userId,
            ),
            vehicleId: Value(_strN(payload['vehicle_id'])),
            planItemId: Value(_strN(payload['plan_item_id'])),
            title: _str(payload['title']),
            body: _str(payload['body']),
            status: Value(_str(payload['status'], fallback: 'unread')),
            dueReason: Value(_strN(payload['due_reason'])),
            cycleKey: Value(_strN(payload['cycle_key']) ?? existing?.cycleKey),
            createdAt: _dt(payload['created_at']) ?? change.serverTs,
            updatedAt: change.serverTs,
          ),
        );
  }

  /// Applies one `vehicle_share` change.
  ///
  /// The payload's `user_id` is the member holding access, so a change
  /// belonging to *this* account also means a vehicle row they do not own
  /// needs its `source`/`permission` stamped — or dropped when access ends.
  Future<void> _applyVehicleShare(SyncChange change, String userId) async {
    final payload = change.payload;
    final id = _idOf(payload, change);
    final vehicleId = _strN(payload['vehicle_id']);
    final shareUserId = _strN(payload['user_id']);
    final isMine = shareUserId != null && shareUserId == userId;

    if (change.op == SyncChangeOp.delete) {
      await (_db.delete(
        _db.vehicleShareRecords,
      )..where((row) => row.id.equals(id))).go();
      if (isMine && vehicleId != null) {
        await _unshareVehicle(vehicleId, userId);
      }
      return;
    }

    if (vehicleId == null || shareUserId == null) return;

    await _db
        .into(_db.vehicleShareRecords)
        .insertOnConflictUpdate(
          VehicleShareRecordsCompanion.insert(
            id: id,
            vehicleId: vehicleId,
            userId: shareUserId,
            grantedBy: Value(_strN(payload['granted_by'])),
            accessLevel: _str(payload['access_level'], fallback: 'view'),
            status: Value(_str(payload['status'], fallback: 'pending')),
            invitedEmail: Value(_strN(payload['invited_email'])),
            shareCode: Value(_strN(payload['share_code'])),
            displayName: Value(_strN(payload['display_name'])),
            email: Value(_strN(payload['email'])),
            acceptedAt: Value(_dt(payload['accepted_at'])),
            createdAt: _dt(payload['created_at']) ?? change.serverTs,
            syncedAt: Value(change.serverTs.toIso8601String()),
          ),
        );

    final active = _str(payload['status'], fallback: 'pending') == 'active';
    if (isMine && active) {
      final vehicle = await (_db.select(
        _db.vehicleRecords,
      )..where((row) => row.id.equals(vehicleId))).getSingleOrNull();
      // Stamp (or re-stamp) whenever the vehicle belongs to someone else —
      // the owner can change the level later, and the row's denormalized
      // permission must follow the share mirror on every active update.
      if (vehicle != null && vehicle.userId != userId) {
        await (_db.update(
          _db.vehicleRecords,
        )..where((row) => row.id.equals(vehicleId))).write(
          VehicleRecordsCompanion(
            source: const Value('shared'),
            permission: Value(_str(payload['access_level'], fallback: 'view')),
          ),
        );
      }
    }
  }

  /// Stamps `source`/`permission` from an already-applied share row. Share
  /// changes can be pulled before the vehicle row exists (page splits,
  /// partial history), so the vehicle insert must pick the level up from the
  /// local share mirror instead of leaving it null forever.
  Future<void> _stampVehicleFromShare(String vehicleId, String userId) async {
    final share =
        await (_db.select(_db.vehicleShareRecords)..where(
              (row) =>
                  row.vehicleId.equals(vehicleId) &
                  row.userId.equals(userId) &
                  row.status.equals('active'),
            ))
            .getSingleOrNull();
    if (share == null) return;
    await (_db.update(
      _db.vehicleRecords,
    )..where((row) => row.id.equals(vehicleId))).write(
      VehicleRecordsCompanion(
        source: const Value('shared'),
        permission: Value(share.accessLevel),
      ),
    );
  }

  /// Drops a vehicle that was only present because it was shared with us.
  /// Vehicles we own are never touched here (ownership beats the `source`
  /// column, which may predate the share stamp).
  Future<void> _unshareVehicle(String vehicleId, String userId) async {
    final vehicle = await (_db.select(
      _db.vehicleRecords,
    )..where((row) => row.id.equals(vehicleId))).getSingleOrNull();
    if (vehicle == null || vehicle.userId == userId) return;
    await (_db.delete(
      _db.vehicleRecords,
    )..where((row) => row.id.equals(vehicleId))).go();
  }

  Future<void> _applyDocument(SyncChange change) async {
    final payload = change.payload;
    final id = _idOf(payload, change);

    if (change.op == SyncChangeOp.delete) {
      final removed = await (_db.select(
        _db.documentRecords,
      )..where((row) => row.id.equals(id))).getSingleOrNull();
      if (removed != null) {
        await detachDocumentReceipts(_db, id, removed.vehicleId, removed.mediaId);
      }
      await (_db.delete(
        _db.documentRecords,
      )..where((row) => row.id.equals(id))).go();
      return;
    }

    final existing = await (_db.select(
      _db.documentRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();

    if (existing != null && !_isWritable(change, existing.updatedAt)) return;

    final remoteUpdatedAt = _dt(payload['updated_at']) ?? change.serverTs;

    if (existing != null) {
      final remoteMedia = _strN(payload['media_id']);
      final pendingUpload = existing.localFilePath != null && existing.mediaId == null;
      await (_db.update(
        _db.documentRecords,
      )..where((row) => row.id.equals(id))).write(
        DocumentRecordsCompanion(
          linksJson: payload.containsKey('links')
              ? Value(jsonEncode(payload['links']))
              : const Value.absent(),
          name: Value(_str(payload['name'], fallback: existing.name)),
          category: Value(
            _str(payload['category'], fallback: existing.category),
          ),
          notes: payload.containsKey('notes')
              ? Value(_strN(payload['notes']))
              : const Value.absent(),
          expiresOn: Value(
            payload.containsKey('expires_on')
                ? _dt(payload['expires_on'])
                : existing.expiresOn,
          ),
          // A metadata-only acknowledgment can still reference the old file
          // until the local replacement has uploaded.
          mediaId: pendingUpload || remoteMedia == null
              ? const Value.absent()
              : Value(remoteMedia),
          localFilePath: !pendingUpload && remoteMedia != null && remoteMedia != existing.mediaId
              ? const Value(null)
              : const Value.absent(),
          createdBy: Value(_strN(payload['created_by']) ?? existing.createdBy),
          updatedAt: Value(remoteUpdatedAt),
        ),
      );
    } else {
      await _db
          .into(_db.documentRecords)
          .insert(
            DocumentRecordsCompanion.insert(
              id: id,
              vehicleId: _str(payload['vehicle_id']),
              name: _str(payload['name']),
              category: _str(payload['category'], fallback: 'other'),
              linksJson: Value(jsonEncode(payload['links'] ?? [])),
              notes: Value(_strN(payload['notes'])),
              expiresOn: Value(_dt(payload['expires_on'])),
              mediaId: Value(_strN(payload['media_id'])),
              createdBy: Value(_strN(payload['created_by'])),
              updatedAt: remoteUpdatedAt,
              createdAt: _dt(payload['created_at']) ?? remoteUpdatedAt,
            ),
          );
    }
  }

  bool _isWritable(SyncChange change, DateTime? localUpdatedAt) {
    if (change.op == SyncChangeOp.archive) return true;
    return authoritative ||
        localUpdatedAt == null ||
        change.serverTs.isAfter(localUpdatedAt);
  }

  String _idOf(Map<String, dynamic> payload, SyncChange change) {
    return _str(payload['id'], fallback: change.entityId);
  }
}

String _str(Object? value, {String fallback = ''}) {
  if (value is String && value.isNotEmpty) return value;
  return fallback;
}

String? _strN(Object? value) {
  if (value is String && value.isNotEmpty) return value;
  return null;
}

double? _dbl(Object? value) => value is num ? value.toDouble() : null;

int? _int(Object? value) =>
    value is int ? value : (value is num ? value.round() : null);

DateTime? _dt(Object? value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}

DateTime _date(Object? value) {
  final parsed = _dt(value) ?? _dateN(value);
  if (parsed != null) return parsed;
  return DateTime.fromMillisecondsSinceEpoch(0);
}

DateTime? _dateN(Object? value) {
  if (value is! String || value.isEmpty) return null;
  final normalized = value.length >= 10 ? value.substring(0, 10) : value;
  return DateTime.tryParse(normalized);
}

List<Map<String, dynamic>> _list(Object? value) {
  if (value is! List) return const [];
  return value.whereType<Map<String, dynamic>>().toList();
}

// Deterministic stand-in when the server omits child ids.
String _uuidLike(String seed, int index) => '$seed-child-$index';
