import 'dart:convert';
import 'dart:io';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/network/api_error.dart';
import 'package:dco_mobile/core/sync/change_applier.dart';
import 'package:dco_mobile/core/sync/outbox_models.dart';
import 'package:dco_mobile/core/sync/outbox_writer.dart';
import 'package:dco_mobile/core/sync/sync_api.dart';
import 'package:dco_mobile/core/sync/sync_engine.dart';
import 'package:dco_mobile/features/documents/data/document_references.dart';
import 'package:dco_mobile/features/documents/data/repositories/document_repository_impl.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/sync/sync_engine_test.dart' show FakeMediaApi, FakeSyncApi;

void main() {
  late AppDatabase db;
  late DocumentRepositoryImpl repo;
  late FakeSyncApi api;
  late FakeMediaApi media;
  late SyncEngine engine;
  late Directory dir;
  late File old;
  late File replacement;
  final now = DateTime.utc(2026);
  final expiry = DateTime.utc(2028);
  const link = DocumentLink(kind: 'service_record', recordId: 'maintenance');

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('renewal');
    old = File('${dir.path}/old.pdf')..writeAsStringSync('old');
    replacement = File('${dir.path}/new.pdf')..writeAsStringSync('new');
    db = AppDatabase(NativeDatabase.memory());
    api = FakeSyncApi();
    media = FakeMediaApi();
    engine = SyncEngine(
      db: db,
      api: api,
      mediaApi: media,
      currentUser: () => 'owner',
      autoSyncEnabled: () => true,
    );
    repo = DocumentRepositoryImpl(db: db, outbox: OutboxWriter(db));
    await db
        .into(db.documentRecords)
        .insert(
          DocumentRecordsCompanion.insert(
            id: 'doc',
            vehicleId: 'car',
            name: 'Insurance',
            category: 'insurance',
            createdBy: const Value('owner'),
            createdAt: now,
            updatedAt: now,
            expiresOn: Value(now),
            mediaId: const Value('old-media'),
            localFilePath: Value(old.path),
            notes: const Value('expired'),
            linksJson: Value(jsonEncode([link.toJson()])),
          ),
        );
  });
  tearDown(() async {
    engine.dispose();
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<Document> renew({File? file}) => repo.update(
    userId: 'owner',
    documentId: 'doc',
    draft: DocumentDraft(
      name: 'Insurance',
      category: DocumentCategory.insurance,
      notes: '',
      links: const [link],
      expiresOn: expiry,
      localFilePath: file?.path,
    ),
  );

  test('renewing without replacement keeps the file, clears notes and retains links', () async {
    final doc = await renew();
    expect(doc.localFilePath, old.path);
    expect(doc.mediaId, 'old-media');
    expect(doc.notes, isNull);
    await engine.syncNow();
    expect(media.uploads, isEmpty);
    expect(api.recordedOps.single.payload, containsPair('notes', null));
    expect(api.recordedOps.single.payload['links'], [link.toJson()]);
    expect(api.recordedOps.single.payload['expires_on'], '2028-01-01');
  });

  test(
    'an offline replacement survives upload failure and the old media echo',
    () async {
      final doc = await renew(file: replacement);
      expect(doc.mediaId, isNull);
      expect(old.existsSync(), isFalse);
      media.uploadError = const ApiError(
        code: 'LIMIT_EXCEEDED',
        message: 'Storage full',
      );
      await engine.syncNow();
      await ChangeApplier(db).apply(
        SyncChange(
          entityType: 'document',
          entityId: 'doc',
          op: SyncChangeOp.upsert,
          payload: {'media_id': 'old-media'},
          serverTs: DateTime.now().toUtc().add(const Duration(days: 1)),
        ),
        userId: 'owner',
      );
      expect((await repo.getById('doc'))!.mediaId, isNull);
      media.uploadError = null;
      await engine.syncNow();
      expect(media.uploads.last.file.path, replacement.path);
      final payload = api.recordedOps.last.payload;
      expect(payload['media_id'], media.uploadedId);
      expect(payload['vehicle_id'], 'car');
      expect(payload['links'], [link.toJson()]);
      expect(payload['expires_on'], '2028-01-01');
      expect(await db.select(db.outboxEntries).get(), isEmpty);
    },
  );

  test(
    'renewal on another device invalidates the previous cached file',
    () async {
      await ChangeApplier(db).apply(
        SyncChange(
          entityType: 'document',
          entityId: 'doc',
          op: SyncChangeOp.upsert,
          payload: {'media_id': 'new-media'},
          serverTs: now.add(const Duration(days: 1)),
        ),
        userId: 'owner',
      );
      final updated = (await repo.getById('doc'))!;
      expect(updated.localFilePath, isNull);
      expect(updated.mediaId, 'new-media');
    },
  );

  for (final replace in [true, false]) {
    test(
      'offline delete shows and detaches old receipts with pending replacement=$replace',
      () async {
        await db
            .into(db.expenseRecords)
            .insert(
              ExpenseRecordsCompanion.insert(
                id: 'expense',
                vehicleId: 'car',
                category: 'insurance',
                amount: 99,
                receiptMediaId: const Value('old-media'),
                receiptLocalPath: Value(old.path),
                incurredOn: now,
                updatedAt: now,
                createdAt: now,
              ),
            );
        await OutboxWriter(db).enqueue(
          userId: 'owner',
          entityType: 'expense',
          entityId: 'expense',
          op: OutboxOp.upsert,
          payload: {'receipt_media_id': 'old-media', 'amount': 99},
        );
        final doc = await renew(file: replace ? replacement : null);
        final references = await documentReferences(db, doc);
        expect(
          references!.records.map((r) => r.kind),
          contains(ReferenceKind.expense),
        );
        await repo.delete(userId: 'owner', documentId: 'doc');
        expect(await repo.getById('doc'), isNull);
        expect((replace ? replacement : old).existsSync(), isFalse);
        final expense = await db.select(db.expenseRecords).getSingle();
        expect(expense.amount, 99);
        expect(expense.receiptMediaId, isNull);
        expect(expense.receiptLocalPath, isNull);
        await engine.syncNow();
        expect(
          api.recordedOps.where((op) => op.entityId == 'doc').single.op,
          'delete',
        );
        expect(
          api.recordedOps
              .singleWhere((op) => op.entityId == 'expense')
              .payload['receipt_media_id'],
          isNull,
        );
        expect(media.uploads, isEmpty);
      },
    );
  }
}
