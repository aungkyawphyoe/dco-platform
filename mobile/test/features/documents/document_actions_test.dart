import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/notifications/local_notification_client.dart';
import 'package:dco_mobile/features/notifications/expiry_providers.dart';
import 'package:dco_mobile/features/notifications/domain/reminder_time.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/features/notifications/domain/document_expiry.dart';
import 'package:dco_mobile/features/notifications/presentation/reminder_sync_controller.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/sync/outbox_writer.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/features/documents/data/mappers/document_mapper.dart';
import 'package:dco_mobile/features/documents/data/repositories/document_repository_impl.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/documents/presentation/screens/document_form_screen.dart';
import 'package:dco_mobile/features/documents/presentation/screens/document_viewer_screen.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../maintenance/suggested_items_scope_test.dart' show vehicle;

class _Scheduler extends ReminderSyncController {
  _Scheduler(super.ref);
  int calls = 0;
  @override
  void schedule() => calls++;
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  final car = vehicle('car', 'owner');
  final today = DateUtils.dateOnly(DateTime.now());
  final expiry = DateUtils.addDaysToDate(today, 5);
  final doc = Document(
    id: 'doc',
    vehicleId: car.id,
    name: 'Cover',
    category: DocumentCategory.warranty,
    expiresOn: expiry,
    mediaId: 'm',
    createdAt: today,
    updatedAt: today,
  );
  late AppDatabase db;
  late DocumentRepositoryImpl repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DocumentRepositoryImpl(db: db, outbox: OutboxWriter(db));
  });
  tearDown(() => db.close());

  Future<AppLocalizations> open(
    WidgetTester tester, {
    bool writable = true,
    String language = 'en',
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(350, 720);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await db.into(db.documentRecords).insert(documentToCompanion(doc));
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('Vault')),
        ),
        GoRoute(
          path: AppRoutes.documentView('doc'),
          builder: (_, _) => const DocumentViewerScreen(documentId: 'doc'),
        ),
        GoRoute(
          path: AppRoutes.documentEdit('doc'),
          builder: (_, state) => DocumentFormScreen(
            documentId: 'doc',
            renewing: state.uri.queryParameters['renew'] == 'true',
          ),
        ),
        GoRoute(
          path: AppRoutes.expenseNew,
          builder: (_, state) => Scaffold(
            body: Text('Expense for ${(state.extra as Document).vehicleId}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('owner'),
          appDatabaseProvider.overrideWithValue(db),
          reminderTimeProvider.overrideWith((_) => Stream.value(const ReminderTime(18, 25))),
          documentExpiryLeadDaysProvider.overrideWith((_) => Stream.value(30)),
          localNotificationClientProvider.overrideWithValue(
            NoopLocalNotificationClient(),
          ),
          reminderSyncControllerProvider.overrideWith((ref) => _Scheduler(ref)),
          documentExpirySourcesProvider.overrideWithValue((
            available: <ExpirySourceId, ExpirySource>{},
            tracked: [
              ExpirySource(id: doc.id, vehicleId: car.id, expiresOn: expiry),
            ],
            vehiclesReady: true,
            licenseReady: true,
          )),
          documentFileProvider(doc.id).overrideWith((_) async => 'cover.pdf'),
          driverOrganizationIdProvider.overrideWithValue(null),
          activeVehicleProvider.overrideWith((_) => Stream.value(car)),
          vehicleByIdProvider(car.id).overrideWith((_) => Stream.value(car)),
          vehicleAccessProvider(car).overrideWithValue(
            VehicleAccess.of(car, 'owner', writable: writable),
          ),
          documentRepositoryProvider.overrideWithValue(repo),
          recordDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: Locale(language),
          theme: buildDcoTheme(
            language == 'en' ? Brightness.light : Brightness.dark,
          ),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await tester.pumpAndSettle();
    router.push(AppRoutes.documentView('doc'));
    await tester.pumpAndSettle();
    return AppLocalizations.of(
      tester.element(find.byType(DocumentViewerScreen)),
    )!;
  }

  testWidgets('Remind me later keeps the deadline and stays in Documents', (
    tester,
  ) async {
    final s = await open(tester);
    await tester.tap(find.text(s.documentRemindLater));
    await tester.pumpAndSettle();
    final picker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(picker.firstDate, DateUtils.addDaysToDate(today, 1));
    expect(picker.lastDate, DateUtils.addDaysToDate(expiry, -1));
    final material = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    );
    await tester.tap(find.text(material.okButtonLabel));
    await tester.pumpAndSettle();
    expect(find.byType(DocumentViewerScreen), findsOneWidget);
    expect((await repo.getById(doc.id))!.expiresOn, expiry);
    expect(await db.select(db.outboxEntries).get(), isEmpty);
    expect(
      find.text(
        s.documentReminderSaved(
          material.formatMediumDate(picker.firstDate),
          material.formatTimeOfDay(const TimeOfDay(hour: 18, minute: 25)),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('read-only vehicle hides delete and renewal', (tester) async {
    await open(tester, writable: false);
    expect(find.text('Cover'), findsOneWidget);
    expect(find.byKey(const Key('document-renew')), findsNothing);
    expect(find.byKey(const Key('document-view-delete')), findsNothing);
  });

  testWidgets('viewer delete requires confirmation and returns to Documents', (
    tester,
  ) async {
    final s = await open(tester);
    for (final confirm in [false, true]) {
      await tester.tap(find.byKey(const Key('document-view-delete')));
      await tester.pumpAndSettle();
      expect(find.text(s.documentFormDeleteTitle), findsOneWidget);
      await tester.tap(find.text(confirm ? s.delete : s.cancel));
      await tester.pumpAndSettle();
      expect(await repo.getById(doc.id), confirm ? isNull : isNotNull);
    }
    expect(find.text('Vault'), findsOneWidget);
  });

  for (final language in ['en', 'my']) {
    testWidgets(
      'renewal keeps the document and offers an optional expense in $language',
      (tester) async {
        final s = await open(tester, language: language);
        await tester.tap(find.byKey(const Key('document-renew')));
        await tester.pumpAndSettle();
        expect(find.text(s.documentRenew), findsOneWidget);
        await tester.tap(find.text(s.documentRenewAction));
        await tester.pumpAndSettle();
        expect(find.text(s.documentRenewInvalid), findsOneWidget);
        await tester.tap(find.byKey(const Key('document-expiry')));
        await tester.pumpAndSettle();
        final dialog = tester.widget<DatePickerDialog>(
          find.byType(DatePickerDialog),
        );
        expect(dialog.firstDate, DateUtils.addDaysToDate(expiry, 1));
        final material = MaterialLocalizations.of(
          tester.element(find.byType(DatePickerDialog)),
        );
        await tester.tap(find.text(material.okButtonLabel));
        await tester.pumpAndSettle();
        await tester.tap(find.text(s.documentRenewAction));
        await tester.pumpAndSettle();
        expect(find.text(s.documentRenewed), findsOneWidget);
        final saved = (await repo.getById(doc.id))!;
        expect(saved.expiresOn, DateUtils.addDaysToDate(expiry, 1));
        expect(saved.mediaId, 'm');
        expect(saved.vehicleId, car.id);
        expect(await db.select(db.expenseRecords).get(), isEmpty);
        await tester.tap(
          find.text(language == 'en' ? s.expenseFormAddTitle : s.done),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Expense for car'),
          language == 'en' ? findsOneWidget : findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
