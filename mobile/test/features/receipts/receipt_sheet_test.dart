import 'dart:convert';
import 'dart:io';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/media/attachment_image_compressor.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/features/documents/providers.dart';
import 'package:dco_mobile/features/fuel/providers.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/receipts/domain/receipt_handoff.dart';
import 'package:dco_mobile/features/receipts/presentation/receipt_sheet.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../maintenance/suggested_items_scope_test.dart' as fixtures;

class _Picker extends AttachmentImagePicker {
  File? photo;
  final events = <String>[];
  final calls = <ImageSource>[];

  @override
  Future<File?> pickOriginal(ImageSource source) async {
    calls.add(source);
    return photo;
  }

  @override
  Future<File> compress(File source, {required String folder}) async {
    events.add('compress ${source.path}');
    return source.copySync('${source.parent.path}/saved.jpg');
  }
}

Future<(AppLocalizations, ReceiptStore)> _openSheet(
  WidgetTester tester,
  _Picker picker,
  String language,
) async {
  final car = fixtures.vehicle('Honda Fit', 'owner');

  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.runAsync(() => db.select(db.appMeta).get());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        recordDatabaseProvider.overrideWithValue(db),
        currentUserIdProvider.overrideWithValue('owner'),
        driverOrganizationIdProvider.overrideWithValue(null),
        activeVehicleProvider.overrideWith((ref) => Stream.value(car)),
        vehicleAccessProvider(car)
            .overrideWithValue(VehicleAccess.of(car, 'owner')),
        seedFuelTypesProvider.overrideWith((ref) async {}),
        fuelCatalogProvider.overrideWith((ref) => Stream.value([])),
        documentsForVehicleProvider(car.id)
            .overrideWith((ref) => Stream.value([])),
        attachmentImagePickerProvider.overrideWithValue(picker),
      ],
      child: MaterialApp(
        theme: ThemeData(
          brightness: language == 'my' ? Brightness.dark : Brightness.light,
          extensions: [
            language == 'my'
                ? DcoTokens.asciiGarageDark
                : DcoTokens.asciiGarageLight,
          ],
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(language),
        home: Scaffold(
          body: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => showReceiptSheet(context),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();
  final s = AppLocalizations.of(tester.element(find.byType(BottomSheet)))!;
  return (s, ReceiptStore(db, 'owner', null, car.id));
}

void main() {
  for (final edit in [false, true]) {
    testWidgets('OCR precedes compression of the same image (edit=$edit)', (
      tester,
    ) async {
      final dir = Directory.systemTemp.createTempSync('receipt-scan');
      addTearDown(() => dir.deleteSync(recursive: true));
      File image(String name) =>
          File('${dir.path}/$name.png')
            ..writeAsBytesSync(img.encodePng(img.Image(width: 20, height: 30)));
      final photo = image('photo');
      final edited = image('edited');
      final picker = _Picker()..photo = photo;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.hunghd.vn/image_cropper'),
        (call) async {
          picker.events.add(
            'crop ${call.arguments["source_path"]} ${call.arguments["compress_format"]}',
          );
          return edited.path;
        },
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('autox/receipt_ocr'),
        (call) async {
          picker.events.add('${call.method} ${call.arguments}');
          return [
            ['Total 3000', 0, 0, 20],
          ];
        },
      );
      final (s, store) = await _openSheet(tester, picker, 'en');
      await tester.tap(
        find.text(edit ? s.documentFormCameraOption : s.receiptGallery),
      );
      await tester.pumpAndSettle();
      if (edit) {
        await tester.tap(find.text(s.receiptCrop));
        // The cropper checks File.exists asynchronously before calling native code.
        for (var i = 0; i < 100 && picker.events.isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        expect(picker.events, isNotEmpty);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(s.receiptRead));
      await tester.pumpAndSettle();
      final input = edit ? edited : photo;
      final beforeSave = [
        if (edit) 'crop ${photo.path} png',
        'recognize ${input.path}',
      ];
      expect(picker.events, beforeSave);
      await tester.ensureVisible(find.text(s.receiptManual));
      await tester.pumpAndSettle();
      await tester.tap(find.text(s.receiptManual));

      await tester.pump(const Duration(seconds: 1));
      expect(picker.events, [...beforeSave, 'compress ${input.path}']);
      expect(
        jsonDecode((await store.read())!)['path'],
        '${dir.path}/saved.jpg',
      );
      expect(photo.existsSync(), isTrue);
    });
  }

  for (final language in ['en', 'my']) {
    testWidgets(
      'Add shows all four sources and keeps the sheet on cancel ($language)',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final picker = _Picker();
        final (s, _) = await _openSheet(tester, picker, language);
        expect(find.text(s.receiptScan), findsNothing);
        for (final label in [
          fixtures.vehicle('Honda Fit', 'owner').displayName,
          s.receiptShare,
          s.documentFormCameraOption,
          s.receiptGallery,
          'PDF',
          s.documentsTitle,
        ]) {
          expect(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.text(label),
            ),
            findsOneWidget,
          );
        }
        for (final label in [s.documentFormCameraOption, s.receiptGallery]) {
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
        }
        expect(picker.calls, [ImageSource.camera, ImageSource.gallery]);
        expect(find.byType(BottomSheet), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byIcon(Icons.add), findsOneWidget);
      },
    );
  }
}
