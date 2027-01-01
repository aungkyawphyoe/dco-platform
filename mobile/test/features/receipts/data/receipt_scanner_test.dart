import 'dart:async';

import 'package:dco_mobile/features/receipts/data/receipt_scanner.dart';
import 'package:dco_mobile/features/receipts/domain/receipt_parser.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('autox/receipt_ocr');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('reassembles price columns by position before parsing', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'recognize');
      expect(call.arguments, 'receipt.jpg');
      return [
        ['Total', 12, 90, 20],
        ['Change', 12, 130, 20],
        ['500', 200, 131, 20],
        ['4500', 200, 88, 20],
      ];
    });
    final draft = await ReceiptScanner().scan('receipt.jpg', catalog: []);
    expect(draft.cost, '4500');
  });

  test(
    'unreadable image leaves the destination open for manual entry',
    () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'ocr_failed'),
      );
      final draft = await ReceiptScanner().scan('bad.jpg', catalog: []);
      expect(draft.kind, ReceiptKind.unknown);
      expect(draft.issues, contains('scan'));
      expect(draft.cost, isNull);
    },
  );

  testWidgets('a stalled recognizer falls back to manual entry', (
    tester,
  ) async {
    final native = Completer<Object?>();
    messenger.setMockMethodCallHandler(channel, (_) => native.future);
    final result = ReceiptScanner().scan('slow.jpg', catalog: []);
    await tester.pump(const Duration(seconds: 16));
    expect((await result).kind, ReceiptKind.unknown);
    native.complete([]);
    await tester.pump();
  });
}
