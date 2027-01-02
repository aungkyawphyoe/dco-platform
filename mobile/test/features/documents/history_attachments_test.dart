import 'dart:io';

import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/documents/presentation/widgets/history_attachments.dart';
import 'package:dco_mobile/features/documents/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  final date = DateTime(2026, 12, 31);
  Document doc(
    String name,
    String kind, {
    String? path,
    String? media,
    String vehicle = 'car',
  }) => Document(
    id: name,
    vehicleId: vehicle,
    name: name,
    category: DocumentCategory.invoice,
    notes: 'Workshop',
    createdAt: date,
    updatedAt: date,
    localFilePath: path,
    mediaId: media,
    links: [DocumentLink(kind: kind, recordId: 'record')],
  );

  Future<void> show(
    WidgetTester tester,
    String kind,
    List<Document> files, {
    String? legacyPath,
    String? legacyMedia,
    DocumentLink? source,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          documentsForVehicleProvider('car')
              .overrideWith((_) => Stream.value(files)),
          expenseDocumentSourceProvider('record')
              .overrideWith((_) => Stream.value(source)),
          documentFileTypeProvider('pdf')
              .overrideWith((_) => Stream.value(DocumentFileType.pdf)),
          documentFileProvider('Remote').overrideWith(
            (_) async => fail('PDF contents must not be requested'),
          ),
          documentFileTypeProvider('photo')
              .overrideWith((_) => Stream.value(DocumentFileType.photo)),
          legacyReceiptImageProvider('photo').overrideWith(
            (_) async => img.encodePng(img.Image(width: 8, height: 8)),
          ),
        ],
        child: MaterialApp(
          theme: ThemeData(extensions: [DcoTokens.asciiGarageLight]),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: HistoryAttachments(
                vehicleId: 'car',
                kind: kind,
                recordId: 'record',
                createdAt: date,
                receiptPath: legacyPath,
                receiptMediaId: legacyMedia,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('fuel images open in a zoomable viewer with document metadata', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('history-doc');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/photo.PNG')
      ..writeAsBytesSync(img.encodePng(img.Image(width: 20, height: 20)));
    await show(tester, 'fuel_log', [
      doc('Fuel slip', 'fuel_log', path: file.path),
      doc('Other', 'service_record'),
      doc('Wrong car', 'fuel_log', vehicle: 'other'),
    ]);
    expect(find.text('Fuel slip'), findsOneWidget);
    expect(find.text('Other'), findsNothing);
    expect(find.text('Wrong car'), findsNothing);
    expect(find.byType(Image), findsOneWidget);
    await tester.tap(find.byIcon(Icons.fullscreen));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.textContaining('Workshop', findRichText: true), findsWidgets);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
  });

  testWidgets('local, cloud PDF and unknown files are metadata only', (
    tester,
  ) async {
    await show(tester, 'service_record', [
      doc('Local', 'service_record', path: 'bill.PDF'),
      doc('Remote', 'service_record', media: 'pdf'),
      doc('Other file', 'service_record', path: 'other.dat'),
    ], legacyPath: 'bill.PDF');
    expect(find.text('Local'), findsOneWidget);
    expect(find.text('Remote'), findsOneWidget);
    expect(find.text('Other file'), findsOneWidget);
    expect(find.text('PDF'), findsNWidgets(2));
    expect(
      find.textContaining('31/12/2026', findRichText: true),
      findsNWidgets(3),
    );
    expect(find.byType(Image), findsNothing);
    for (final tile in tester.widgetList<ListTile>(find.byType(ListTile))) {
      expect(tile.onTap, isNull);
    }
  });

  testWidgets('legacy expense receipt appears without a document link', (
    tester,
  ) async {
    await show(tester, 'expense', [], legacyMedia: 'photo');
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Receipt'), findsOneWidget);
  });

  testWidgets('derived expense shows the originating fleet log receipt', (
    tester,
  ) async {
    await show(tester, 'expense', [
      doc('Station', 'fuel_log', path: 'slip.pdf'),
    ], source: const DocumentLink(kind: 'fuel_log', recordId: 'record'));
    expect(find.text('Station'), findsOneWidget);
  });

  testWidgets('no empty documents heading for unrelated attachments', (
    tester,
  ) async {
    await show(tester, 'fuel_log', [doc('Other', 'expense')]);
    expect(find.text('Documents'), findsNothing);
    expect(find.byType(ListTile), findsNothing);
  });
}
