import 'dart:convert';
import 'dart:io';

import '../../../../core/database/document_links.dart';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/outbox_models.dart';
import '../../../../core/sync/outbox_writer.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../domain/entities/document.dart';
import '../../domain/document_failure.dart';
import '../../domain/repositories/document_repository.dart';
import '../mappers/document_mapper.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  DocumentRepositoryImpl({
    required AppDatabase db,
    required OutboxWriter outbox,
    SyncEngine? syncEngine,
    Uuid uuid = const Uuid(),
  }) : _db = db,
       _outbox = outbox,
       _sync = syncEngine,
       _uuid = uuid;

  final AppDatabase _db;
  final OutboxWriter _outbox;
  final SyncEngine? _sync;
  final Uuid _uuid;

  @override
  Stream<List<Document>> watchForVehicle(String vehicleId) {
    final query = _db.select(_db.documentRecords)
      ..where((row) => row.vehicleId.equals(vehicleId))
      ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]);
    return query.watch().map((rows) => rows.map(documentFromDrift).toList());
  }

  @override
  Future<Document?> getById(String id) async {
    final row = await (_db.select(
      _db.documentRecords,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    return documentFromDrift(row);
  }

  @override
  Future<Document> add({
    required String userId,
    required String vehicleId,
    required DocumentDraft draft,
  }) async {
    _assertDraft(draft);
    final now = DateTime.now().toUtc();
    final doc = Document(
      id: _uuid.v4(),
      vehicleId: vehicleId,
      name: draft.name.trim(),
      category: draft.category,
      notes: _emptyToNull(draft.notes),
      links: draft.links,
      expiresOn: draft.expiresOn,
      localFilePath: draft.localFilePath,
      createdBy: userId,
      updatedAt: now,
      createdAt: now,
    );

    await _db.transaction(() async {
      await _validateExpenseLinks(doc);
      await _db.into(_db.documentRecords).insert(documentToCompanion(doc));
      await _outbox.enqueue(
        userId: userId,
        entityType: OutboxEntityType.document,
        entityId: doc.id,
        op: OutboxOp.upsert,
        payload: doc.toWriteJson(),
      );
    });

    _sync?.requestSync();
    return doc;
  }

  @override
  Future<Document> update({
    required String userId,
    required String documentId,
    required DocumentDraft draft,
  }) async {
    _assertDraft(draft);
    final (existing, updated) = await _db.transaction(() async {
      final existing = await getById(documentId);
      if (existing == null) throw const DocumentNotFoundFailure();
      final replacing =
          draft.localFilePath != null &&
          draft.localFilePath != existing.localFilePath;
      if (replacing && existing.mediaId != null) {
        await rememberDocumentMedia(_db, documentId, existing.mediaId!);
      }
      final updated = existing.copyWith(
        name: draft.name.trim(),
        category: draft.category,
        notes: _emptyToNull(draft.notes),
        links: draft.links,
        expiresOn: draft.expiresOn,
        localFilePath: draft.localFilePath,
        mediaId: replacing ? null : existing.mediaId,
        updatedAt: DateTime.now().toUtc(),
      );
      await _validateExpenseLinks(updated, previous: existing);
      await (_db.update(_db.documentRecords)
            ..where((row) => row.id.equals(documentId)))
          .write(documentToCompanion(updated));
      await _outbox.enqueue(
        userId: userId,
        entityType: OutboxEntityType.document,
        entityId: documentId,
        op: OutboxOp.upsert,
        payload: updated.toWriteJson(),
      );
      return (existing, updated);
    });

    if (existing.localFilePath != null &&
        existing.localFilePath != updated.localFilePath) {
      await _deleteLocalFile(existing.localFilePath);
    }

    _sync?.requestSync();
    return updated;
  }

  @override
  Future<void> delete({
    required String userId,
    required String documentId,
  }) async {
    final existing = await _db.transaction(() async {
      final existing = await getById(documentId);
      if (existing == null) throw const DocumentNotFoundFailure();
      await detachDocumentReceipts(
        _db,
        existing.id,
        existing.vehicleId,
        existing.mediaId,
      );
      // Personal deletes are idempotent. Fleet mutations require every queued revision.
      if (!_outbox.derivesExpenses) {
        await (_db.delete(_db.outboxEntries)..where(
              (row) =>
                  row.userId.equals(userId) &
                  row.entityType.equals(OutboxEntityType.document) &
                  row.entityId.equals(documentId) &
                  row.op.equals(OutboxOp.upsert.storage),
            ))
            .go();
      }
      await (_db.delete(
        _db.documentRecords,
      )..where((row) => row.id.equals(documentId))).go();
      await _outbox.enqueue(
        userId: userId,
        entityType: OutboxEntityType.document,
        entityId: documentId,
        op: OutboxOp.delete,
        payload: {'id': documentId, 'vehicle_id': existing.vehicleId},
      );
      return existing;
    });

    await _deleteLocalFile(existing.localFilePath);
    _sync?.requestSync();
  }

  Future<void> _validateExpenseLinks(Document doc, {Document? previous}) async {
    final seen = <String>{};
    for (final link in doc.links.where((link) => link.kind == 'expense')) {
      final id = link.recordId;
      if (!seen.add(id)) {
        throw const DocumentValidationFailure('Duplicate expense link');
      }
      if (previous?.links.any(link.matches) == true) continue;
      final expense =
          await (_db.select(_db.expenseRecords)..where(
                (row) =>
                    row.id.equals(id) & row.vehicleId.equals(doc.vehicleId),
              ))
              .getSingleOrNull();
      if (expense == null) {
        throw const DocumentValidationFailure(
          'Choose an expense on this vehicle',
        );
      }
      if (expense.receiptMediaId != null ||
          expense.receiptLocalPath != null ||
          await hasExpenseDocument(_db, id)) {
        throw const DocumentValidationFailure(
          'Remove the existing receipt first',
        );
      }
      // Personal logs share their expense ID. Driver expenses can have a
      // server-assigned ID with the source stored in the organization metadata.
      final source = await _db
          .customSelect(
            'SELECT 1 FROM service_records WHERE id = ? '
            'UNION ALL SELECT 1 FROM fuel_logs WHERE id = ? LIMIT 1',
            variables: [Variable(id), Variable(id)],
          )
          .getSingleOrNull();
      final meta =
          await (_db.select(_db.appMeta)
                ..where((row) => row.key.equals('org_record:expense:$id')))
              .getSingleOrNull();
      final data = meta?.value == null
          ? null
          : jsonDecode(meta!.value!) as Map<String, dynamic>;
      if (source != null ||
          data?['source_id'] != null ||
          data?['admin_corrected_by'] != null) {
        throw const DocumentValidationFailure('This expense is read-only');
      }
    }
  }

  void _assertDraft(DocumentDraft draft) {
    if (draft.name.trim().isEmpty) {
      throw const DocumentValidationFailure('Name is required');
    }
    if (draft.name.trim().length > 120) {
      throw const DocumentValidationFailure(
        'Name must be 120 characters or less',
      );
    }
  }

  Future<void> _deleteLocalFile(String? path) async {
    if (path == null || path.isEmpty) return;
    // A legacy receipt can still own the old file after a replacement.
    final retained = await _db
        .customSelect(
          'SELECT 1 FROM ${_db.expenseRecords.actualTableName} WHERE receipt_local_path = ? '
          'UNION ALL SELECT 1 FROM ${_db.serviceRecordRows.actualTableName} WHERE receipt_local_path = ? '
          'UNION ALL SELECT 1 FROM ${_db.documentRecords.actualTableName} WHERE local_file_path = ? LIMIT 1',
          variables: [Variable(path), Variable(path), Variable(path)],
        )
        .getSingleOrNull();
    if (retained != null) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Local cleanup is best-effort.
    }
  }

  String? _emptyToNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
