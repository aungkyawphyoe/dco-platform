import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../documents/domain/entities/document.dart';
import '../../expenses/domain/entities/expense.dart';
import '../../garage/access_provider.dart';
import '../../garage/providers.dart';
import 'receipt_parser.dart';

export 'receipt_parser.dart';

/// One checkpoint per account, organization and vehicle. The final transaction
/// deletes the exact revision it read, so a stale form cannot consume a retry.
class ReceiptStore {
  ReceiptStore(this.db, this.user, this.org, this.vehicleId);
  final AppDatabase db;
  final String user, vehicleId;
  final String? org;
  String get key => 'receipt_scan:$user:${org ?? "personal"}:$vehicleId';

  bool valid(WidgetRef ref) {
    final vehicle = ref.read(activeVehicleProvider).valueOrNull;
    return vehicle != null &&
        !vehicle.archived &&
        vehicle.id == vehicleId &&
        ref.read(currentUserIdProvider) == user &&
        ref.read(driverOrganizationIdProvider) == org &&
        identical(db, ref.read(recordDatabaseProvider)) &&
        ref.read(vehicleAccessProvider(vehicle)).canCreate;
  }

  Future<bool> locked(String id) async {
    if (org == null) return false;
    final row = await (db.select(
      db.appMeta,
    )..where((r) => r.key.equals('org_record:document:$id'))).getSingleOrNull();
    if (row?.value == null) return false;
    final meta = jsonDecode(row!.value!);
    return meta['admin_corrected_by'] != null || meta['source_id'] != null;
  }

  Future<String?> read() async => (await (db.select(
    db.appMeta,
  )..where((r) => r.key.equals(key))).getSingleOrNull())?.value;

  Future<String> checkpoint({
    required ReceiptDraft draft,
    String? path,
    Document? document,
    String? previous,
    int page = 0,
  }) async {
    if ((path == null) == (document == null) ||
        (document != null && document.vehicleId != vehicleId)) {
      throw ArgumentError('Expected one receipt for the current vehicle');
    }
    final value = jsonEncode({
      'id': const Uuid().v4(),
      'path': path,
      'document': document?.id,
      'page': page,
      'kind': draft.kind.name,
      'fuel': draft.fuelTypeId,
      'amount': draft.amount,
      'unit': draft.unit,
      'cost': draft.cost,
      'merchant': draft.merchant,
      'date': draft.date?.toIso8601String(),
      'odometer': draft.odometer,
      'distance': draft.odometerUnit,
      'tax': draft.tax,
      'price': draft.unitPrice,
      'category': draft.expenseCategory?.name,
      'issues': draft.issues,
      'items': [
        for (final i in draft.items)
          [i.description, i.total, i.quantity, i.unitPrice],
      ],
    });
    if (previous == null) {
      await db
          .into(db.appMeta)
          .insert(AppMetaCompanion.insert(key: key, value: Value(value)));
    } else {
      final n =
          await (db.update(db.appMeta)
                ..where((r) => r.key.equals(key) & r.value.equals(previous)))
              .write(AppMetaCompanion(value: Value(value)));
      if (n != 1) throw StateError('Receipt has changed');
    }
    return value;
  }

  Future<void> consume(String revision) async {
    final n = await (db.delete(
      db.appMeta,
    )..where((r) => r.key.equals(key) & r.value.equals(revision))).go();
    if (n != 1) throw StateError('Receipt has already been saved or discarded');
  }

  Future<void> discard(String revision) async {
    await consume(revision);
    final path = jsonDecode(revision)['path'] as String?;
    if (path != null) {
      try {
        await File(path).delete();
      } on FileSystemException {
        // The temporary file may already be missing.
      }
    }
  }

  static ReceiptDraft decode(Map<String, dynamic> m) => ReceiptDraft(
    kind: ReceiptKind.values.byName(m['kind']),
    fuelTypeId: m['fuel'],
    amount: m['amount'],
    unit: m['unit'],
    cost: m['cost'],
    merchant: m['merchant'],
    date: DateTime.tryParse(m['date'] ?? ''),
    odometer: m['odometer'],
    odometerUnit: m['distance'],
    tax: m['tax'],
    unitPrice: m['price'],
    expenseCategory: m['category'] == null
        ? null
        : ExpenseCategory.values.byName(m['category']),
    issues: Map<String, String>.from(m['issues']),
    items: [
      for (final i in m['items'])
        (
          description: i[0] as String,
          total: i[1] as String,
          quantity: i[2] as String?,
          unitPrice: i[3] as String?,
        ),
    ],
  );
}

class ReceiptHandoff {
  const ReceiptHandoff(
    this.store,
    this.revision,
    this.draft,
    this.document,
    this.localPath,
  );
  final ReceiptStore store;
  final String revision;
  final ReceiptDraft draft;
  final Document? document;
  final String? localPath;
  String get vehicleId => store.vehicleId;
  bool validFor(WidgetRef ref, String vehicleId) =>
      vehicleId == this.vehicleId && store.valid(ref);

  Future<void> consume(WidgetRef ref, String vehicleId) async {
    if (!validFor(ref, vehicleId)) throw StateError('Receipt context changed');
    if (document case final doc?) {
      final current = await ref
          .read(documentRepositoryProvider)
          .getById(doc.id);
      if (current == null ||
          current.vehicleId != vehicleId ||
          current.mediaId != doc.mediaId ||
          current.localFilePath != doc.localFilePath ||
          !ref
              .read(
                vehicleAccessProvider(
                  ref.read(activeVehicleProvider).valueOrNull,
                ),
              )
              .canEditRecord(current.createdBy) ||
          await store.locked(doc.id)) {
        throw StateError('Document changed');
      }
    } else if (localPath == null || !await File(localPath!).exists()) {
      throw StateError('Receipt missing');
    }
    if (!validFor(ref, vehicleId)) throw StateError('Receipt context changed');
    await store.consume(revision);
  }
}
