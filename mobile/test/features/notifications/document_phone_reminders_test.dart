import 'dart:ui';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/features/notifications/domain/reminder_time.dart';
import 'package:dco_mobile/core/notifications/local_notification_client.dart';
import 'package:dco_mobile/features/notifications/data/document_expiry_store.dart';
import 'package:dco_mobile/features/notifications/data/document_phone_reminders.dart';
import 'package:dco_mobile/features/notifications/domain/document_expiry.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DocumentExpiryStore store;
  late _Phone client;
  late DocumentPhoneReminders service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = DocumentExpiryStore(db, 'owner');
    client = _Phone();
    service = DocumentPhoneReminders(client);
  });

  tearDown(() => db.close());

  Future<void> sync(
    DateTime now,
    List<ExpirySource> sources, {
    int leadDays = 30,
    ReminderTime time = ReminderTime.standard,
    bool allowed = true,
    bool vehiclesReady = true,
    bool licenseReady = true,
    bool Function()? isCurrent,
  }) => service.sync(
    store: store,
    userId: 'owner',
    sources: sources,
    vehiclesReady: vehiclesReady,
    licenseReady: licenseReady,
    leadDays: leadDays,
    time: time,
    allowed: allowed,
    locale: const Locale('en'),
    isCurrent: isCurrent ?? () => true,
    now: now,
  );

  final policy = ExpirySource(
    id: 'policy',
    vehicleId: 'car',
    name: 'Private policy filename',
    expiresOn: DateTime(2027, 2, 15),
  );
  final license = ExpirySource(id: 'license', expiresOn: DateTime(2027, 3, 15));

  test('documents, license and follow-ups move to the preferred time', () async {
    final now = DateTime(2027, 1, 2);
    await store.remindLater(policy, DateTime(2027, 2, 5));
    await sync(now, [policy, license]);
    final ids = client.pending.keys.toSet();
    await sync(now, [policy, license], time: const ReminderTime(18, 25));
    expect(client.pending.keys, unorderedEquals(ids));
    expect(client.pending.values, unorderedEquals([
      DateTime(2027, 1, 16, 18, 25),
      DateTime(2027, 2, 5, 18, 25),
      DateTime(2027, 2, 15, 18, 25),
      DateTime(2027, 2, 13, 18, 25),
      DateTime(2027, 3, 15, 18, 25),
    ]));
  });

  test('a follow-up survives restart, moves and cancels on renewal while expiry stays scheduled', () async {
    final now = DateTime(2027, 2, 1, 10);
    final due = DateTime(2027, 2, 15, 9);
    await sync(now, [policy]);
    await store.remindLater(policy, DateTime(2027, 2, 3));
    store = DocumentExpiryStore(db, 'owner');
    await sync(now, [policy]);
    expect(
      client.pending.values,
      unorderedEquals([DateTime(2027, 2, 3, 9), due]),
    );
    await store.remindLater(policy, DateTime(2027, 2, 4));
    await sync(now, [policy]);
    expect(
      client.pending.values,
      unorderedEquals([DateTime(2027, 2, 4, 9), due]),
    );
    client.limit = 1;
    await sync(now, [policy]);
    expect(client.pending.values, [due]);
    client.limit = null;
    await sync(now, [
      ExpirySource(
        id: policy.id,
        vehicleId: policy.vehicleId,
        expiresOn: DateTime(2028, 2, 15),
      ),
    ]);
    expect(client.pending.values.every((date) => date.year == 2028), isTrue);
    await sync(now, [policy]);
    expect(client.pending.values, [due]);
  });

  test(
    'overdue follow-up is local to one account and cancels on deletion',
    () async {
      final now = DateTime(2027, 2, 16);
      await store.remindLater(policy, DateTime(2027, 2, 17));
      store = DocumentExpiryStore(db, 'other');
      await sync(now, [policy]);
      expect(client.pending, isEmpty);
      store = DocumentExpiryStore(db, 'owner');
      await sync(now, [policy]);
      expect(client.pending.values, [DateTime(2027, 2, 17, 9)]);
      await sync(now, []);
      expect(client.pending, isEmpty);
    },
  );

  test(
    'schedules both phone alerts and moves the warning when settings change',
    () async {
      final now = DateTime(2026, 12, 9);
      await sync(now, [policy]);
      expect(
        client.pending.values,
        unorderedEquals([DateTime(2027, 1, 16, 9), DateTime(2027, 2, 15, 9)]),
      );
      expect(client.kind, LocalNotificationKind.documentExpiry);
      expect(client.body, isNot(contains(policy.name)));
      expect(DocumentPhoneReminders.tapUser(client.payload!), 'owner');
      expect(DocumentPhoneReminders.tapUser('{"planItemId":"other"}'), isNull);

      final originalIds = client.pending.keys.toSet();
      await sync(now, [policy], leadDays: 45);
      expect(client.pending.keys.toSet(), originalIds);
      expect(
        client.pending.values,
        unorderedEquals([DateTime(2027, 1, 1, 9), DateTime(2027, 2, 15, 9)]),
      );
    },
  );

  test(
    'renews and deletes without removing maintenance or loading license alarms',
    () async {
      final now = DateTime(2026, 12, 9);
      client.pending[10] = DateTime(2027, 1, 1);
      await sync(now, [policy, license]);
      final old = client.pending.keys.where((id) => id < 0).toSet();
      expect(old, hasLength(4));

      final renewed = ExpirySource(
        id: policy.id,
        vehicleId: policy.vehicleId,
        expiresOn: DateTime(2028, 2, 15),
      );
      await sync(now, [renewed], licenseReady: false);
      expect(client.pending.keys.where(old.contains), hasLength(2));
      expect(client.pending.containsKey(10), isTrue);
      expect(client.pending.length, 5);

      await sync(now, []);
      expect(client.pending.keys, [10]);
    },
  );

  test(
    'reconciles a fired alarm once and lets an inexact pending alarm finish',
    () async {
      await sync(DateTime(2026, 12, 9), [policy]);
      final warningId = client.pending.entries
          .singleWhere((entry) => entry.value.month == 1)
          .key;
      await sync(DateTime(2027, 1, 16, 10), [policy]);
      expect(client.pending.containsKey(warningId), isTrue);
      expect(client.shown, isEmpty);

      client.pending.remove(warningId);
      service = DocumentPhoneReminders(client);
      await sync(DateTime(2027, 1, 17), [policy]);
      expect(client.shown, isEmpty);

      client.pending.clear();
      await sync(DateTime(2027, 2, 16), [policy]);
      expect(client.shown, isEmpty);
    },
  );

  test('shows one current alert if first seen after expiry and respects permission', () async {
    final now = DateTime(2027, 2, 16);
    await sync(now, [policy], allowed: false);
    expect(client.shown, isEmpty);
    expect(client.pending, isEmpty);

    await sync(now, [policy]);
    await sync(now, [policy]);
    expect(client.shown, hasLength(1));
    expect(client.pending, isEmpty);
  });

  test('preserves existing maintenance capacity and cancels an alarm started during sign-out', () async {
    final now = DateTime(2026, 12, 9);
    client
      ..pending[10] = DateTime(2027, 2, 10)
      ..limit = 2;
    await sync(now, [policy, license]);
    expect(
      client.pending.values,
      unorderedEquals([DateTime(2027, 2, 10), DateTime(2027, 1, 16, 9)]),
    );

    var current = true;
    client.onSchedule = () => current = false;
    await sync(now, [policy, license], isCurrent: () => current);
    expect(client.pending.keys, [10]);
  });
}

class _Phone extends NoopLocalNotificationClient {
  final pending = <int, DateTime>{};
  int? limit;
  LocalNotificationKind? kind;
  String? body;
  String? payload;
  void Function()? onSchedule;

  @override
  int? get pendingLimit => limit;

  @override
  Future<List<int>> pendingIds() async => pending.keys.toList();

  @override
  Future<void> cancel(int id) async {
    pending.remove(id);
    await super.cancel(id);
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime fireAt,
    String? payload,
    LocalNotificationKind kind = LocalNotificationKind.maintenance,
  }) async {
    pending[id] = fireAt;
    this.kind = kind;
    this.body = body;
    this.payload = payload;
    onSchedule?.call();
  }
}
