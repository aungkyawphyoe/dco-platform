import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/features/documents/data/document_references.dart';
import 'package:dco_mobile/features/documents/data/mappers/document_mapper.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/documents/presentation/widgets/document_confirmation.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  late AppDatabase db;
  final date = DateTime(2026, 12, 3);
  final doc = Document(
    id: 'doc',
    name: 'December receipt',
    vehicleId: 'car',
    category: DocumentCategory.receipt,
    mediaId: 'receipt',
    createdAt: date,
    updatedAt: date,
  );
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  Future<void> seed() async {
    await db
        .into(db.documentRecords)
        .insert(
          documentToCompanion(
            doc.copyWith(
              links: [
                const DocumentLink(kind: 'service_record', recordId: 'service'),
                const DocumentLink(kind: 'fuel_log', recordId: 'fuel'),
              ],
            ),
          ),
        );
    for (final id in ['service', 'legacy']) {
      await db
          .into(db.serviceRecordRows)
          .insert(
            ServiceRecordRowsCompanion.insert(
              id: id,
              vehicleId: 'car',
              title: id == 'service' ? 'Oil change' : 'Wheel alignment',
              servicedOn: date,
              totalCost: 20,
              receiptMediaId: const Value('receipt'),
              updatedAt: date,
              createdAt: date,
            ),
          );
    }
    await db
        .into(db.fuelLogRecords)
        .insert(
          FuelLogRecordsCompanion.insert(
            id: 'fuel',
            userId: 'owner',
            vehicleId: 'car',
            kind: 'fuel',
            fuelTypeId: 'diesel',
            fuelTypeName: 'Diesel',
            unit: 'L',
            loggedOn: date,
            amount: 10,
            cost: 20,
            updatedAt: date,
            createdAt: date,
          ),
        );
    for (final vehicle in ['car', 'other-car']) {
      await db
          .into(db.expenseRecords)
          .insert(
            ExpenseRecordsCompanion.insert(
              id: 'expense-$vehicle',
              vehicleId: vehicle,
              category: 'parking',
              amount: 5,
              incurredOn: date,
              receiptMediaId: const Value('receipt'),
              updatedAt: date,
              createdAt: date,
            ),
          );
    }
  }

  test(
    'fresh links and legacy receipts are vehicle-scoped and deduplicated',
    () async {
      await seed();
      final snapshot = await documentReferences(db, doc);
      expect(
        snapshot!.records.map((record) => record.label),
        unorderedEquals(['Oil change', 'Wheel alignment', 'Diesel', 'parking']),
      );
      expect(snapshot.records.map((record) => record.date), everyElement(date));
    },
  );

  for (final locale in ['en', 'my']) {
    for (final replacing in [false, true]) {
      testWidgets('linked confirmation $locale replacing=$replacing', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(const Size(320, 568));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await seed();
        bool? result;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [recordDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: buildDcoTheme(
                replacing ? Brightness.dark : Brightness.light,
              ),
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) => TextButton(
                    onPressed: () async {
                      result = await confirmDocumentChange(
                        context,
                        ref,
                        doc,
                        replacing: replacing,
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(AlertDialog));
        final s = AppLocalizations.of(context)!;
        expect(find.text(doc.name), findsOneWidget);
        expect(find.textContaining('Oil change'), findsOneWidget);
        expect(find.textContaining('Diesel'), findsOneWidget);
        expect(find.textContaining(s.expenseCategoryParking), findsOneWidget);
        expect(
          find.text(MaterialLocalizations.of(context).formatCompactDate(date)),
          findsNWidgets(4),
        );
        expect(
          find.text(
            replacing
                ? s.documentConfirmReplaceBody
                : s.documentConfirmDeleteLinks,
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(s.cancel));
        await tester.pumpAndSettle();
        expect(result, isFalse);
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(replacing ? s.documentFormReplaceFile : s.delete),
        );
        await tester.pumpAndSettle();
        expect(result, isTrue);

        // With no links, only deletion still requires confirmation.
        await db.delete(db.documentRecords).go();
        await db.delete(db.serviceRecordRows).go();
        await db.delete(db.expenseRecords).go();
        await db.into(db.documentRecords).insert(documentToCompanion(doc));
        result = null;
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        if (replacing) {
          expect(find.byType(AlertDialog), findsNothing);
          expect(result, isTrue);
        } else {
          expect(find.text(s.documentFormDeleteBody), findsOneWidget);
          expect(find.text(s.documentConfirmDeleteLinks), findsNothing);
          await tester.tap(find.text(s.cancel));
          await tester.pumpAndSettle();
          expect(result, isFalse);
        }
      });
    }
  }
}
