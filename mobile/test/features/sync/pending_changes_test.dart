import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/sync/sync_engine.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/core/units/mileage_unit.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/features/sync/presentation/screens/pending_changes_screen.dart';
import 'package:dco_mobile/features/sync/presentation/screens/sync_status_screen.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';

class _Database extends Mock implements AppDatabase {}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  test(
    'only non-parked changes for this account contribute to both views',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('me'),
          recordDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);
      for (final (user, parked, attempts) in [
        ('me', false, 0),
        ('me', false, 5),
        ('me', true, 0),
        ('other', false, 0),
      ]) {
        await db
            .into(db.outboxEntries)
            .insert(
              OutboxEntriesCompanion.insert(
                userId: user,
                entityType: 'expense',
                entityId: 'same',
                op: 'upsert',
                payload: '{}',
                clientTs: DateTime(2026),
                attemptCount: Value(attempts),
                parked: Value(parked),
              ),
            );
      }
      expect(await container.read(pendingOutboxCountProvider.future), 2);
      final rows = await container.read(pendingChangesProvider.future);
      expect(rows.map((r) => r.attemptCount), [0, 5]);
      expect(rows.every((r) => r.userId == 'me' && !r.parked), isTrue);
      expect(await container.read(parkedOutboxCountProvider.future), 1);
    },
  );

  testWidgets('status excludes rejections and opens live grouped changes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final changes = StreamController<List<OutboxEntry>>.broadcast();
    addTearDown(changes.close);
    OutboxEntry entry(
      int id,
      String type,
      String payload, {
      String op = 'upsert',
    }) => OutboxEntry(
      id: id,
      userId: 'me',
      entityId: 'abcdef123456',
      entityType: type,
      op: op,
      payload: payload,
      clientTs: DateTime(2026, 2, 3, 10, id),
      attemptCount: 0,
      parked: false,
    );
    final rows = [
      entry(1, 'service_record', '{"title":"Oil change"}'),
      entry(
        2,
        'expense',
        '{"category":"parking","amount":5000,"currency":"MMK"}',
      ),
      entry(3, 'service_record', '{"title":"Oil and filter"}'),
      entry(4, 'document', '{}', op: 'delete'),
      entry(5, 'unknown', 'invalid'),
    ];
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SyncStatusScreen()),
        GoRoute(
          path: AppRoutes.pendingChanges,
          builder: (_, _) => const PendingChangesScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pendingOutboxCountProvider.overrideWith(
            (ref) => changes.stream.map((rows) => rows.length),
          ),
          parkedOutboxCountProvider.overrideWith((ref) => Stream.value(2)),
          pendingChangesProvider.overrideWith((ref) => changes.stream),
          garageVehiclesProvider.overrideWith((ref) => Stream.value([])),
          lengthUnitProvider.overrideWithValue(MileageUnit.km),
          syncStatusProvider.overrideWith(
            (ref) => Stream.value(const SyncState()),
          ),
          organizationReviewsProvider.overrideWith((ref) => Stream.value([])),
          connectivityProvider.overrideWith(
            (ref) => Stream.value([ConnectivityResult.wifi]),
          ),
          autoSyncProvider.overrideWith(
            (ref) => AutoSyncNotifier(_Database(), null),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: buildDcoTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    changes.add(rows);
    await tester.pumpAndSettle();
    expect(find.text('5 changes waiting to sync'), findsNWidgets(2));
    expect(find.text('Rejected changes'), findsOneWidget);
    await tester.tap(find.text('Pending Changes'));
    await tester.pump();
    changes.add(rows);
    await tester.pumpAndSettle();
    expect(find.text('Service records'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Oil change'), findsOneWidget);
    expect(find.text('Oil and filter'), findsOneWidget);
    expect(find.text('Parking · 5K MMK'), findsOneWidget);
    expect(find.textContaining('Delete ·'), findsOneWidget);
    expect(find.text('Record #abcdef12'), findsNWidgets(2));
    expect(find.text('invalid'), findsNothing);
    changes.add([]);
    await tester.pumpAndSettle();
    expect(find.text('No pending changes'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('No pending changes'), findsNWidgets(2));
    expect(find.text('Rejected changes'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
