import 'package:flutter/services.dart';

import '../../fuel/domain/entities/fuel_catalog_type.dart';
import '../domain/receipt_parser.dart';

typedef _Fragment = ({String text, double left, double center, double height});

/// Accepts a local, upright image or a rasterized PDF page.
class ReceiptScanner {
  static const _channel = MethodChannel('autox/receipt_ocr');

  Future<ReceiptDraft> scan(
    String path, {
    required List<FuelCatalogType> catalog,
  }) async {
    List<List<Object?>> lines;
    try {
      final result = await _channel
          .invokeListMethod<List<Object?>>('recognize', path)
          .timeout(const Duration(seconds: 15), onTimeout: () => null);
      lines = result ?? [];
    } on PlatformException {
      lines = [];
    } on MissingPluginException {
      lines = [];
    }
    if (lines.isEmpty) {
      return const ReceiptDraft(
        kind: ReceiptKind.unknown,
        items: [],
        issues: {'scan': 'No text recognized. Enter manually.'},
      );
    }
    return ReceiptParser().parse(_readRows(lines), catalog: catalog);
  }

  // Native recognizers often return labels and prices in separate columns.
  String _readRows(List<List<Object?>> lines) {
    final fragments = <_Fragment>[];
    for (final line in lines) {
      if (line case [String text, num left, num top, num height]) {
        fragments.add((
          text: text,
          left: left.toDouble(),
          center: top + height / 2,
          height: height.toDouble(),
        ));
      }
    }
    fragments.sort((a, b) => a.center.compareTo(b.center));
    final rows = <List<_Fragment>>[];
    for (final fragment in fragments) {
      if (rows.isEmpty ||
          fragment.center - rows.last.first.center >
              rows.last.first.height * 0.5) {
        rows.add([]);
      }
      rows.last.add(fragment);
    }
    return rows
        .map((row) {
          row.sort((a, b) => a.left.compareTo(b.left));
          return row.map((f) => f.text).join(' ');
        })
        .join('\n');
  }
}
