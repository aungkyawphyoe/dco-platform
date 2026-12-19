import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'outbox_models.dart';

Future<void> removeArchivedVehicleDetails(
  AppDatabase db, {
  required String vehicleId,
  required String userId,
  required DateTime archivedAt,
}) async {
  final vehicle = await (db.select(
    db.vehicleRecords,
  )..where((row) => row.id.equals(vehicleId))).getSingleOrNull();
  if (vehicle == null) return;

  final paths = <String?>[vehicle.photoLocalPath];
  final recordIds = <String>{vehicleId};
  await db.transaction(() async {
    final documents = await (db.select(
      db.documentRecords,
    )..where((row) => row.vehicleId.equals(vehicleId))).get();
    final services = await (db.select(
      db.serviceRecordRows,
    )..where((row) => row.vehicleId.equals(vehicleId))).get();
    final expenses = await (db.select(
      db.expenseRecords,
    )..where((row) => row.vehicleId.equals(vehicleId))).get();
    final fuel = await (db.select(
      db.fuelLogRecords,
    )..where((row) => row.vehicleId.equals(vehicleId))).get();
    paths.addAll(documents.map((row) => row.localFilePath));
    paths.addAll(services.map((row) => row.receiptLocalPath));
    paths.addAll(expenses.map((row) => row.receiptLocalPath));
    recordIds.addAll(documents.map((row) => row.id));
    recordIds.addAll(services.map((row) => row.id));
    recordIds.addAll(expenses.map((row) => row.id));
    recordIds.addAll(fuel.map((row) => row.id));
    final tripIds = db.selectOnly(db.tripRecords)
      ..addColumns([db.tripRecords.id])
      ..where(db.tripRecords.vehicleId.equals(vehicleId));
    final serviceIds = services.map((row) => row.id);
    await (db.delete(
      db.serviceLineRecords,
    )..where((row) => row.serviceRecordId.isIn(serviceIds))).go();
    await (db.delete(
      db.servicePartRecords,
    )..where((row) => row.serviceRecordId.isIn(serviceIds))).go();
    await (db.delete(
      db.expensePartRecords,
    )..where((row) => row.expenseId.isIn(expenses.map((row) => row.id)))).go();
    await (db.delete(
      db.tripGpsPoints,
    )..where((row) => row.tripId.isInQuery(tripIds))).go();
    await (db.delete(
      db.tripGpsJobs,
    )..where((row) => row.tripId.isInQuery(tripIds))).go();

    for (final table in <TableInfo>[
      db.documentRecords,
      db.serviceRecordRows,
      db.expenseRecords,
      db.fuelLogRecords,
      db.planItemRecords,
      db.partRecords,
      db.tripRecords,
      db.warrantyRecords,
      db.notificationRecords,
      db.vehicleShareRecords,
      db.vehicleShareInvitationRecords,
    ]) {
      await db.customUpdate(
        'DELETE FROM "${table.actualTableName}" WHERE vehicle_id = ?',
        variables: [Variable(vehicleId)],
        updates: {table},
      );
    }

    final pending = await (db.select(
      db.outboxEntries,
    )..where((row) => row.userId.equals(userId))).get();
    final obsolete = pending
        .where((row) {
          final payload = jsonDecode(row.payload) as Map<String, dynamic>;
          final belongsToVehicle =
              recordIds.contains(row.entityId) ||
              payload['vehicle_id'] == vehicleId;
          return belongsToVehicle &&
              !(row.entityType == OutboxEntityType.vehicle &&
                  row.op == OutboxOp.archive.storage);
        })
        .map((row) => row.id);
    await (db.delete(
      db.outboxEntries,
    )..where((row) => row.id.isIn(obsolete))).go();
    await (db.update(
      db.vehicleRecords,
    )..where((row) => row.id.equals(vehicleId))).write(
      VehicleRecordsCompanion(
        archived: const Value(true),
        archivedAt: Value(archivedAt),
        updatedAt: Value(archivedAt),
        name: const Value('Archived vehicle'),
        nickname: const Value(null),
        licensePlate: const Value(''),
        vin: const Value(null),
        color: const Value(null),
        mileage: const Value(0),
        purchaseDate: const Value(null),
        purchasePrice: const Value(null),
        photoLocalPath: const Value(null),
        photoMediaId: const Value(null),
      ),
    );
    final next =
        await (db.select(db.vehicleRecords)
              ..where(
                (row) => row.userId.equals(userId) & row.archived.equals(false),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])
              ..limit(1))
            .getSingleOrNull();
    await (db.update(db.userProfiles)..where(
          (row) =>
              row.userId.equals(userId) & row.activeVehicleId.equals(vehicleId),
        ))
        .write(UserProfilesCompanion(activeVehicleId: Value(next?.id)));
    await (db.delete(db.appMeta)..where(
          (row) =>
              row.key.equals('pending_active_vehicle:$userId') &
              row.value.equals(vehicleId),
        ))
        .go();
  });

  for (final path in paths.whereType<String>().toSet()) {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // The archived records stay inaccessible if a file was already removed.
    }
  }
}
