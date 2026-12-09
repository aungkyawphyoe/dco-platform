import 'dart:async';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/entities/driving_license.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/notifications/data/document_expiry_store.dart';
import 'package:dco_mobile/features/notifications/domain/document_expiry.dart';
import 'package:dco_mobile/features/notifications/domain/entities/notification.dart';
import 'package:dco_mobile/features/notifications/domain/reminder_policy.dart';
import 'package:dco_mobile/features/notifications/expiry_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DocumentExpiryStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = DocumentExpiryStore(db, 'owner');
  });

  tearDown(() => db.close());

  test('records each eligible phase once and preserves dismissal', () async {
    final source = ExpirySource(
      id: 'policy',
      vehicleId: 'car',
      expiresOn: DateTime(2026, 12, 31),
    );
    Future<void> checkOn(DateTime date) =>
        store.recordEligible([source], now: date, leadDays: 30);

    await checkOn(DateTime(2026, 11, 30));
    expect(await store.watchAlerts().first, isEmpty);
    await checkOn(DateTime(2026, 12, 1, 23));
    final upcoming = (await store.watchAlerts().first).single;
    expect(upcoming.phase, ReminderPhase.upcoming);
    await store.setStatus(upcoming.key, NotificationStatus.dismissed);
    await checkOn(DateTime(2026, 12, 2));
    expect(
      (await store.watchAlerts().first).single.status,
      NotificationStatus.dismissed,
    );
    expect(source.phaseOn(DateTime(2026, 12, 2), 30), ReminderPhase.upcoming);

    await checkOn(DateTime(2026, 12, 31));
    await checkOn(DateTime(2027, 1, 1));
    final alerts = await store.watchAlerts().first;
    expect(
      alerts.map((alert) => alert.phase),
      unorderedEquals(ReminderPhase.values),
    );
  });

  test('an already-expired license produces one event and renewal starts a new cycle', () async {
    final now = DateTime(2026, 12, 20);
    final expired = ExpirySource(
      id: 'license',
      expiresOn: DateTime(2026, 12, 1),
    );
    final renewed = ExpirySource(
      id: 'license',
      expiresOn: DateTime(2027, 12, 1),
    );

    await store.recordEligible([expired], now: now, leadDays: 30);
    expect((await store.watchAlerts().first).single.phase, ReminderPhase.due);
    expect(renewed.phaseOn(now, 30), isNull);

    await store.recordEligible(
      [renewed],
      now: DateTime(2027, 11, 5),
      leadDays: 30,
    );
    expect(await store.watchAlerts().first, hasLength(2));
    final otherAccount = DocumentExpiryStore(db, 'owner:other');
    expect(await otherAccount.watchAlerts().first, isEmpty);
  });

  test(
    'lead time and cached license expiry stay scoped to the account',
    () async {
      final other = DocumentExpiryStore(db, 'other');
      expect(await store.watchLeadDays().first, 30);
      await store.saveLeadDays(45);
      expect(await store.watchLeadDays().first, 45);
      expect(await other.watchLeadDays().first, 30);

      final expiry = DateTime(2027, 1, 15);
      await store.cacheLicense(
        DrivingLicense(
          id: 'personal',
          userId: 'owner',
          expiryDate: expiry,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
      );
      expect((await store.watchLicense().first)?.expiresOn, expiry);
      expect(await other.watchLicense().first, isNull);
      await store.cacheLicense(null);
      expect(await store.watchLicense().first, isNull);
    },
  );
  test(
    'changing the window generates a license alert without opening the feed',
    () async {
      final now = DateTime.now();
      final license = DrivingLicense(
        id: 'personal',
        userId: 'owner',
        expiryDate: DateTime(now.year, now.month, now.day + 45),
        createdAt: now,
        updatedAt: now,
      );
      final container = ProviderContainer(
        overrides: [
          documentExpiryStoreProvider.overrideWithValue(store),
          myDrivingLicenseProvider.overrideWith((ref) => license),
          garageVehiclesProvider.overrideWith((ref) => Stream.value([])),
          driverOrganizationIdProvider.overrideWithValue(null),
        ],
      );
      addTearDown(container.dispose);
      container.listen(documentExpirySyncProvider, (_, _) {});
      await container.read(documentExpiryLeadDaysProvider.future);
      await container.read(myDrivingLicenseProvider.future);
      await container.pump();
      await container.read(documentExpirySyncProvider.future);
      expect(await store.watchAlerts().first, isEmpty);

      final changed = Completer<void>();
      container.listen(documentExpiryLeadDaysProvider, (_, next) {
        if (next.asData?.value == 50 && !changed.isCompleted) {
          changed.complete();
        }
      });
      await store.saveLeadDays(50);
      await changed.future;
      await container.pump();
      await container.read(documentExpirySyncProvider.future);
      final alert = (await store.watchAlerts().first).single;
      expect(alert.source, (id: 'personal', vehicleId: null));
      expect(alert.phase, ReminderPhase.upcoming);
    },
  );
}
