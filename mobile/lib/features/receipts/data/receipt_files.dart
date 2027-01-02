import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/media/media_api.dart';
import '../../documents/domain/entities/document.dart';

Future<File> importReceiptPdf(File source) async {
  final size = await source.length();
  if (size > MediaApi.maxBytes) throw const FormatException('size');
  if (size < 5 ||
      !listEquals(await source.openRead(0, 5).first, '%PDF-'.codeUnits)) {
    throw const FormatException('pdf');
  }
  final root = await getApplicationDocumentsDirectory();
  final target = File('${root.path}/documents/${const Uuid().v4()}.pdf');
  await target.parent.create(recursive: true);
  return source.copy(target.path);
}

Future<({File file, int count})> renderReceiptPage(
  File source,
  int index,
) async {
  final page = await const MethodChannel(
    'autox/receipt_ocr',
  ).invokeListMethod<Object?>('pdfPage', {'path': source.path, 'page': index});
  if (page case [int count, Uint8List bytes]) {
    final root = await getTemporaryDirectory();
    final file = await File('${root.path}/${const Uuid().v4()}.jpg')
        .writeAsBytes(bytes);
    return (file: file, count: count);
  }
  throw const FormatException('pdf');
}

/// Compare only already authorized local bytes. Avoid reading unrelated files
/// or downloading the vehicle's entire history on a metered connection.
Future<Document?> duplicateReceipt(
  File file,
  Document? selected,
  List<Document> documents,
) async {
  if (selected != null && selected.links.isNotEmpty) return selected;
  if (documents.isEmpty) return null;
  final size = await file.length();
  Hash? digest;
  for (final doc in documents) {
    final path = doc.localFilePath;
    if (path == null || doc.id == selected?.id || doc.links.isEmpty) continue;
    try {
      final other = File(path);
      if (await other.length() != size) continue;
      digest ??= await compute(_digest, file.path);
      if (digest == await compute(_digest, path)) return doc;
    } on FileSystemException {
      // The cached copy may have been evicted since the list was read.
    }
  }
  return null;
}

Future<Hash> _digest(String path) async =>
    Sha256().hash(await File(path).readAsBytes());
