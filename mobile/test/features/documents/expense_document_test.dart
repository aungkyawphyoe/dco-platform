import 'dart:convert';
import 'dart:io';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/sync/change_applier.dart';
import 'package:dco_mobile/core/sync/outbox_writer.dart';
import 'package:dco_mobile/core/sync/sync_api.dart';
import 'package:dco_mobile/features/documents/data/document_references.dart';
import 'package:dco_mobile/features/documents/data/repositories/document_repository_impl.dart';
import 'package:dco_mobile/features/documents/domain/document_failure.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:dco_mobile/features/expenses/domain/entities/expense.dart';
import 'package:dco_mobile/features/expenses/domain/expense_failure.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DocumentRepositoryImpl documents;
  late ExpenseRepositoryImpl expenses;
  final date = DateTime(2026, 1, 1);
  const link = DocumentLink(kind: 'expense', recordId: 'parking');
  late File file;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final outbox = OutboxWriter(db);
    documents = DocumentRepositoryImpl(db: db, outbox: outbox);
    expenses = ExpenseRepositoryImpl(db: db, outbox: outbox);
    final dir = await Directory.systemTemp.createTemp('expense-doc');
    addTearDown(() => dir.delete(recursive: true));
    file = File('${dir.path}/parking.pdf')..writeAsStringSync('%PDF-1.7');
    await db
        .into(db.expenseRecords)
        .insert(
          ExpenseRecordsCompanion.insert(
            id: link.recordId,
            vehicleId: 'v',
            category: 'parking',
            amount: 1700,
            incurredOn: date,
            updatedAt: date,
            createdAt: date,
          ),
        );
  });
  tearDown(() => db.close());

  Future<Document> attach({String vehicleId = 'v'}) => documents.add(
    userId: 'owner',
    vehicleId: vehicleId,
    draft: DocumentDraft(
      name: 'Parking invoice',
      category: DocumentCategory.receipt,
      localFilePath: file.path,
      links: const [link],
    ),
  );

  test('delete confirmation includes an offline expense and removing the PDF retains the total', () async {
    final doc = await attach();
    final snapshot = await documentReferences(db, doc);
    expect(snapshot!.records.single, (
      kind: ReferenceKind.expense,
      label: 'parking',
      date: date,
    ));
    final written = await db.select(db.outboxEntries).getSingle();
    expect(jsonDecode(written.payload)['links'], [link.toJson()]);
    await documents.delete(userId: 'owner', documentId: doc.id);
    expect((await expenses.getById('parking'))!.amount, 1700);
    expect(await file.exists(), isFalse);
  });

  for (final remote in [false, true]) {
    test(
      '${remote ? 'remote' : 'local'} expense deletion strips queued links and keeps the PDF',
      () async {
        final doc = await attach();
        if (remote) {
          await ChangeApplier(db).apply(
            SyncChange(
              entityType: 'expense',
              entityId: 'parking',
              op: SyncChangeOp.delete,
              payload: const {},
              serverTs: date,
            ),
            userId: 'owner',
          );
        } else {
          await expenses.delete(userId: 'owner', expenseId: 'parking');
        }
        expect((await documents.getById(doc.id))!.links, isEmpty);
        final entry = (await db.select(db.outboxEntries).get()).singleWhere(
          (op) => op.entityType == 'document',
        );
        expect(jsonDecode(entry.payload)['links'], isEmpty);
        expect(await file.exists(), isTrue);
      },
    );
  }

  test('cross-vehicle links, second documents and duplicate direct receipts are rejected', () async {
    await expectLater(
      attach(vehicleId: 'another'),
      throwsA(isA<DocumentValidationFailure>()),
    );
    await attach();
    await expectLater(attach(), throwsA(isA<DocumentValidationFailure>()));
    await expectLater(
      expenses.update(
        userId: 'owner',
        expenseId: 'parking',
        draft: ExpenseDraft(
          category: ExpenseCategory.parking,
          amount: 1700,
          incurredOn: date,
          receiptLocalPath: 'other.jpg',
        ),
      ),
      throwsA(isA<ExpenseValidationFailure>()),
    );
    expect(await db.select(db.documentRecords).get(), hasLength(1));
    expect(await db.select(db.outboxEntries).get(), hasLength(1));
  });

  test('preserve an existing legacy photo', () async {
    await db
        .update(db.expenseRecords)
        .write(const ExpenseRecordsCompanion(receiptMediaId: Value('legacy')));
    await expectLater(attach(), throwsA(isA<DocumentValidationFailure>()));
    expect((await expenses.getById('parking'))!.receiptMediaId, 'legacy');
  });

  test('a linked expense must be corrected through its source', () async {
    await db
        .into(db.appMeta)
        .insert(
          AppMetaCompanion.insert(
            key: 'org_record:expense:parking',
            value: const Value('{"source_id":"fuel"}'),
          ),
        );
    await expectLater(attach(), throwsA(isA<DocumentValidationFailure>()));
    expect(await db.select(db.outboxEntries).get(), isEmpty);
  });
}
