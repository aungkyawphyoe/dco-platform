import 'dart:io';
import 'dart:ui' as ui;

import 'package:dco_mobile/features/fuel/domain/entities/fuel_catalog_type.dart';
import 'package:dco_mobile/features/receipts/data/receipt_scanner.dart';
import 'package:dco_mobile/features/receipts/data/receipt_files.dart';
import 'package:dco_mobile/features/receipts/domain/receipt_parser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('English fuel POS image through native OCR and parser', (
    tester,
  ) async {
    final directory = await Directory.systemTemp.createTemp('receipt_test');
    addTearDown(() => directory.delete(recursive: true));
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawColor(Colors.white, BlendMode.src);
    final painter = TextPainter(
      text: const TextSpan(
        style: TextStyle(fontSize: 44, height: 1.6, color: Colors.black),
        text: 'RIVER STATION\nDate 2026-12-28\nDiesel\nVolume 20.00 L\nUnit Price 2850\nOdometer 48210 km\nTax 0.00\nTotal 57000\nCash 60000\nChange 3000',
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, const Offset(48, 48));
    painter.dispose();
    final picture = recorder.endRecording();
    final image = await picture.toImage(800, 840);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    final file = await File('${directory.path}/fuel.png')
        .writeAsBytes(data!.buffer.asUint8List());
    final draft = await ReceiptScanner().scan(
      file.path,
      catalog: [
        FuelCatalogType(
          id: 'diesel',
          userId: 'test',
          name: 'Diesel',
          kind: FuelCatalogKind.liquid,
          unit: 'L',
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
      ],
    );
    expect(draft.kind, ReceiptKind.refuel);
    expect(draft.fuelTypeId, 'diesel');
    expect(draft.amount, '20.00');
    expect(draft.cost, '57000');
    expect(draft.date, DateTime(2026, 12, 28));
    expect(draft.unitPrice, '2850');
    expect(draft.odometer, '48210');
    expect(draft.tax, '0.00');
    expect(draft.merchant, 'RIVER STATION');
  });
  testWidgets('PDF page selection preserves both source pages', (tester) async {
    final directory = await Directory.systemTemp.createTemp('receipt_pdf');
    addTearDown(() => directory.delete(recursive:true));
    final bytes = StringBuffer('%PDF-1.4\n');
    final offsets = <int>[];
    for(final object in [
      '<< /Type /Catalog /Pages 2 0 R >>',
      '<< /Type /Pages /Count 2 /Kids [3 0 R 4 0 R] >>',
      for(final index in [5,6])'<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 400] /Resources << >> /Contents $index 0 R >>',
      for(final shade in [0,1])'<< /Length 20 >>\nstream\n$shade g 0 0 300 400 re f\nendstream',
    ]){
      offsets.add(bytes.length);
      bytes.writeln('${offsets.length} 0 obj\n$object\nendobj');
    }
    final xref = bytes.length;
    bytes.writeln('xref\n0 7\n0000000000 65535 f ');
    for(final offset in offsets){bytes.writeln('${offset.toString().padLeft(10,"0")} 00000 n ');}
    bytes.writeln('trailer\n<< /Size 7 /Root 1 0 R >>\nstartxref\n$xref\n%%EOF');
    final pdf = await File('${directory.path}/receipt.pdf').writeAsString(bytes.toString());
    final first = await renderReceiptPage(pdf,0);
    final second = await renderReceiptPage(pdf,1);
    addTearDown(first.file.delete);
    addTearDown(second.file.delete);
    expect(first.count,2);
    expect(second.count,2);
    expect(await first.file.readAsBytes(), isNot(await second.file.readAsBytes()));
    expect(await pdf.readAsString(),bytes.toString());
  });
}
