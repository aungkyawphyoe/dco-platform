import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/document_links.dart';
import '../domain/entities/document.dart';
import 'mappers/document_mapper.dart';

enum ReferenceKind { maintenance, fuel, expense }

typedef DocumentReference = ({
  ReferenceKind kind,
  String? label,
  DateTime? date,
});

/// Resolve one snapshot from the current account or organization database.
/// A document can reference a service through both its links and an old receipt.
Future<({String name, List<DocumentReference> records})?> documentReferences(
  AppDatabase db,
  Document document,
) => db.transaction(() async {
  final row =
      await (db.select(db.documentRecords)..where(
            (r) =>
                r.id.equals(document.id) &
                r.vehicleId.equals(document.vehicleId),
          ))
          .getSingleOrNull();
  if (row == null) return null;
  final current = documentFromDrift(row);
  final media = await documentReceiptMedia(db, current.id, current.mediaId);
  final services = <String>{};
  final fuels = <String>{};
  final expenses = <String>{};
  for (final link in current.links) {
    switch (link.kind) {
      case 'service_record':
        services.add(link.recordId);
      case 'fuel_log':
        fuels.add(link.recordId);
      case 'expense':
        expenses.add(link.recordId);
    }
  }
  final records = <DocumentReference>[];
  if (services.isNotEmpty || media != null) {
    final matches =
        await (db.select(db.serviceRecordRows)..where(
              (r) =>
                  r.vehicleId.equals(current.vehicleId) &
                  (r.id.isIn(services) |
                      (media == null
                          ? const Constant(false)
                          : r.receiptMediaId.equals(media))),
            ))
            .get();
    for (final service in matches) {
      services.remove(service.id);
      records.add((
        kind: ReferenceKind.maintenance,
        label: service.title,
        date: service.servicedOn,
      ));
    }
  }
  if (fuels.isNotEmpty) {
    final matches =
        await (db.select(db.fuelLogRecords)..where(
              (r) => r.vehicleId.equals(current.vehicleId) & r.id.isIn(fuels),
            ))
            .get();
    for (final fuel in matches) {
      fuels.remove(fuel.id);
      records.add((
        kind: ReferenceKind.fuel,
        label: fuel.fuelTypeName,
        date: fuel.loggedOn,
      ));
    }
  }
  if (expenses.isNotEmpty || media != null) {
    final matches =
        await (db.select(db.expenseRecords)..where(
              (r) =>
                  r.vehicleId.equals(current.vehicleId) &
                  (r.id.isIn(expenses) |
                      (media == null
                          ? const Constant(false)
                          : r.receiptMediaId.equals(media))),
            ))
            .get();
    for (final expense in matches) {
      expenses.remove(expense.id);
      records.add((
        kind: ReferenceKind.expense,
        label: expense.category,
        date: expense.incurredOn,
      ));
    }
  }
  // A referenced log may not have arrived in the local sync yet.
  for (final _ in services) {
    records.add((kind: ReferenceKind.maintenance, label: null, date: null));
  }
  for (final _ in fuels) {
    records.add((kind: ReferenceKind.fuel, label: null, date: null));
  }
  for (final _ in expenses) {
    records.add((kind: ReferenceKind.expense, label: null, date: null));
  }
  return (name: current.name, records: records);
});
