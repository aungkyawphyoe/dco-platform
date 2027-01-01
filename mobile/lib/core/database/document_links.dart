import 'dart:convert';

import 'package:drift/drift.dart';

import 'app_database.dart';

Future<bool> hasExpenseDocument(AppDatabase db, String expenseId) async {
  final match = await db.customSelect(
    r"""
    SELECT 1 FROM documents AS d, json_each(d.links_json) AS link
    WHERE json_extract(link.value, '$.kind') = 'expense'
      AND json_extract(link.value, '$.record_id') = ?
    LIMIT 1
    """,
    variables: [Variable(expenseId)],
  ).getSingleOrNull();
  return match != null;
}

/// A deleted log detaches its documents, including queued offline writes.
/// The file records and bytes remain available in Documents.
Future<void> detachDocumentLinks(
  AppDatabase db,
  String kind,
  String recordId,
) async {
  bool matches(dynamic link) =>
      link is Map && link['kind'] == kind && link['record_id'] == recordId;
  for (final doc in await db.select(db.documentRecords).get()) {
    final links = jsonDecode(doc.linksJson) as List;
    if (!links.any(matches)) continue;
    await (db.update(
      db.documentRecords,
    )..where((r) => r.id.equals(doc.id))).write(
      DocumentRecordsCompanion(
        linksJson: Value(
          jsonEncode(links.where((link) => !matches(link)).toList()),
        ),
      ),
    );
  }
  final pending = await (db.select(
    db.outboxEntries,
  )..where((r) => r.entityType.equals('document'))).get();
  for (final op in pending) {
    final payload = jsonDecode(op.payload) as Map<String, dynamic>;
    final links = payload['links'];
    if (links is! List || !links.any(matches)) continue;
    payload['links'] = links.where((link) => !matches(link)).toList();
    await (db.update(db.outboxEntries)..where((r) => r.id.equals(op.id))).write(
      OutboxEntriesCompanion(payload: Value(jsonEncode(payload))),
    );
  }
}

// A replacement has no new media ID until upload. Until its upsert is
// acknowledged, the server still deletes receipts pointing to the old file.
String _previousMediaKey(String id) => 'document_previous_media:$id';

Future<void> rememberDocumentMedia(AppDatabase db, String id, String mediaId) =>
    db
        .into(db.appMeta)
        .insert(
          AppMetaCompanion.insert(
            key: _previousMediaKey(id),
            value: Value(mediaId),
          ),
          mode: InsertMode.insertOrIgnore,
        );

Future<String?> documentReceiptMedia(
  AppDatabase db,
  String id,
  String? current,
) async {
  final previous = await (db.select(
    db.appMeta,
  )..where((r) => r.key.equals(_previousMediaKey(id)))).getSingleOrNull();
  return previous?.value ?? current;
}

Future<void> forgetDocumentMedia(
  AppDatabase db,
  String id, {
  String? acknowledged,
}) async {
  await (db.delete(db.appMeta)..where(
        (r) =>
            r.key.equals(_previousMediaKey(id)) &
            (acknowledged == null
                ? const Constant(true)
                : r.value.equals(acknowledged).not()),
      ))
      .go();
}

Future<void> detachDocumentReceipts(
  AppDatabase db,
  String documentId,
  String vehicleId,
  String? currentMedia,
) async {
  final mediaId = await documentReceiptMedia(db, documentId, currentMedia);
  await forgetDocumentMedia(db, documentId);
  if (mediaId == null) return;
  await (db.update(db.serviceRecordRows)..where(
        (r) => r.vehicleId.equals(vehicleId) & r.receiptMediaId.equals(mediaId),
      ))
      .write(
        const ServiceRecordRowsCompanion(
          receiptMediaId: Value(null),
          receiptLocalPath: Value(null),
        ),
      );
  await (db.update(db.expenseRecords)..where(
        (r) => r.vehicleId.equals(vehicleId) & r.receiptMediaId.equals(mediaId),
      ))
      .write(
        const ExpenseRecordsCompanion(
          receiptMediaId: Value(null),
          receiptLocalPath: Value(null),
        ),
      );
  for (final op in await db.select(db.outboxEntries).get()) {
    final payload = jsonDecode(op.payload) as Map<String, dynamic>;
    if (payload['receipt_media_id'] != mediaId ||
        (payload['vehicle_id'] != null && payload['vehicle_id'] != vehicleId)) {
      continue;
    }
    payload['receipt_media_id'] = null;
    await (db.update(db.outboxEntries)..where((r) => r.id.equals(op.id))).write(
      OutboxEntriesCompanion(payload: Value(jsonEncode(payload))),
    );
  }
}
