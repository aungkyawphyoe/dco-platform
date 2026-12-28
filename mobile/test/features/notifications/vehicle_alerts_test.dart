import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/features/notifications/domain/reminder_time.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/core/units/mileage_unit.dart';
import 'package:dco_mobile/core/notifications/local_notification_client.dart';
import 'package:dco_mobile/features/expenses/domain/entities/expense.dart';
import 'package:dco_mobile/features/fuel/domain/entities/fuel_log.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/plan_item.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/service_record.dart';
import 'package:dco_mobile/features/notifications/data/document_expiry_store.dart';
import 'package:dco_mobile/features/notifications/data/document_phone_reminders.dart';
import 'package:dco_mobile/features/notifications/data/vehicle_alert_store.dart';
import 'package:dco_mobile/features/notifications/data/vehicle_phone_alerts.dart';
import 'package:dco_mobile/features/notifications/domain/entities/notification.dart';
import 'package:dco_mobile/features/notifications/domain/vehicle_alerts.dart';
import 'package:dco_mobile/features/notifications/presentation/vehicle_alert_routes.dart';
import 'package:dco_mobile/features/notifications/presentation/screens/vehicle_recap_screen.dart';
import 'package:dco_mobile/features/notifications/vehicle_alert_providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../maintenance/suggested_items_scope_test.dart' show vehicle;

void main() {
  final car = vehicle('car', 'owner');
  final date = DateTime(2026, 12, 1);
  final plan = PlanItem(
    id: 'service',
    vehicleId: car.id,
    name: 'Oil',
    enabled: true,
    createdAt: date,
    updatedAt: date,
    nextDueMileage: 10000,
  );

  Expense cost(String id, String currency, double amount) => Expense(
    id: id,
    vehicleId: car.id,
    category: ExpenseCategory.other,
    amount: amount,
    currency: currency,
    incurredOn: date,
    createdAt: date,
    updatedAt: date,
  );

  FuelLog fill(int day, double miles, {String status = 'full'}) => FuelLog(
    id: 'fill-$day',
    userId: 'owner',
    vehicleId: car.id,
    kind: FuelLogKind.refuel,
    fuelTypeId: 'fuel',
    fuelTypeName: 'Fuel',
    unit: 'L',
    loggedOn: DateTime(2026, 12, day),
    amount: 40,
    cost: 10,
    odometer: miles,
    updatedAt: date,
    createdAt: date,
    fillStatus: status,
  );

  ServiceRecord reading(DateTime on, double miles) => ServiceRecord(
    id: 'reading',
    vehicleId: car.id,
    title: 'Reading',
    servicedOn: on,
    odometer: miles,
    totalCost: 0,
    items: const [],
    createdAt: on,
    updatedAt: on,
  );

  VehicleAlertInput data({
    List<Expense> expenses = const [],
    List<FuelLog> fuel = const [],
    List<ServiceRecord> service = const [],
    List<PlanItem> plans = const [],
  }) => (
    vehicle: car,
    expenses: expenses,
    fuel: fuel,
    service: service,
    plans: plans,
  );

  test('recap uses the expense ledger once and separates currencies at year rollover', () {
    final input = data(
      expenses: [cost('fill-1', 'MMK', 100), cost('expense', 'USD', 15)],
      fuel: [fill(1, 100)],
      service: [reading(DateTime(2026, 12, 29), 300)],
    );
    final planner = VehicleAlertPlan([input], DateTime(2027, 1, 1, 10));
    final recap = planner.recap(date).single;
    expect(recap.spending, {'MMK': 100, 'USD': 15});
    expect(recap.reading, (on: DateTime(2026, 12, 29), miles: 300.0));
    final alert = planner.alerts().single;
    expect(alert.kind, VehicleAlertKind.monthlyRecap);
    expect(vehicleAlertRoute(alert), endsWith('/recap?month=2026-12'));
    expect(VehicleAlertPlan([data()], date).alerts(), isEmpty);
  });

  test(
    'forecast uses the median gap and suppresses weak or overdue histories',
    () {
      final logs = [fill(1, 100), fill(6, 250), fill(12, 325), fill(19, 440)];
      VehicleAlert? estimate(DateTime now, List<FuelLog> logs) =>
          VehicleAlertPlan([data(fuel: logs)], now)
              .alerts()
              .where((alert) => alert.kind == VehicleAlertKind.estimatedRefuel)
              .firstOrNull;
      final alert = estimate(DateTime(2026, 12, 20), logs)!;
      expect(alert.fireAt, DateTime(2026, 12, 24, 9));
      expect(vehicleAlertRoute(alert), endsWith('/fuel/new?vehicle=car'));
      expect(
        estimate(DateTime(2026, 12, 20), [
          ...logs,
          fill(20, 480, status: 'partial'),
        ]),
        isNull,
      );
      expect(estimate(DateTime(2027, 1, 4), logs), isNull);
      expect(
        estimate(DateTime(2026, 12, 20), [
          fill(1, 100),
          fill(3, 200),
          fill(5, 300),
          fill(19, 440),
        ]),
        isNull,
      );
    },
  );

  test(
    'odometer nudges depend on a mileage target and reset with a newer reading',
    () {
      final now = DateTime(2027, 1, 4);
      List<VehicleAlert> odometer(VehicleAlertInput input) =>
          VehicleAlertPlan([input], now)
              .alerts()
              .where((alert) => alert.kind == VehicleAlertKind.updateOdometer)
              .toList();
      final stale = reading(DateTime(2026, 12, 1), 300);
      expect(odometer(data(service: [stale])), isEmpty);
      final old = odometer(data(service: [stale], plans: [plan])).single;
      expect(old.fireAt, DateTime(2026, 12, 31, 9));
      expect(vehicleAlertRoute(old), endsWith('register?reading=car'));
      final fresh = reading(DateTime(2027, 1, 4), 340);
      final next = odometer(data(service: [stale, fresh], plans: [plan]))
          .single;
      expect(next.key, isNot(old.key));
      expect(next.fireAt.isAfter(now), isTrue);
    },
  );

  test('all vehicle alerts use the selected local hour and minute', () {
    final input = data(
      fuel: [fill(1, 100), fill(6, 250), fill(12, 325), fill(19, 440)],
      plans: [plan],
    );
    final alerts = VehicleAlertPlan(
      [input], DateTime(2026, 12, 20), time: const ReminderTime(17, 35),
    ).alerts();
    expect({for (final alert in alerts) alert.kind: alert.fireAt}, {
      VehicleAlertKind.monthlyRecap: DateTime(2027, 1, 1, 17, 35),
      VehicleAlertKind.estimatedRefuel: DateTime(2026, 12, 24, 17, 35),
      VehicleAlertKind.updateOdometer: DateTime(2027, 1, 18, 17, 35),
    });
  });

  test('moving recap to a past hour cancels the pending later alarm', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = VehicleAlertStore(db, 'owner');
    final phone = NoopLocalNotificationClient();
    final now = DateTime(2027, 1, 1, 12);
    final input = data(expenses: [cost('a', 'MMK', 1)]);
    Future<void> refresh(ReminderTime time) => VehiclePhoneAlerts(phone).sync(
      alerts: VehicleAlertPlan([input], now, time: time).alerts(),
      enabled: {VehicleAlertKind.monthlyRecap},
      store: store,
      userId: 'owner',
      locale: const Locale('en'),
      now: now,
      isCurrent: () => true,
    );
    await refresh(const ReminderTime(15, 30));
    expect(phone.scheduled, hasLength(1));
    await refresh(const ReminderTime(8, 15));
    expect(phone.scheduled, isEmpty);
    expect(phone.shown, isEmpty);
  });

  test('phone recap opts in and can be cancelled without affecting other reminders', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = VehicleAlertStore(db, 'owner');
    final phone = NoopLocalNotificationClient();
    final service = VehiclePhoneAlerts(phone);
    final recap = VehicleAlertPlan([
      data(expenses: [cost('a', 'MMK', 1)]),
    ], date).alerts().single;
    phone.scheduled.addAll([42, -17]);

    Future<void> sync(List<VehicleAlert> alerts) async => service.sync(
      alerts: alerts,
      enabled: await store.watchPhonePreferences().first,
      store: store,
      userId: 'owner',
      locale: const Locale('en'),
      now: date,
      isCurrent: () => true,
    );
    await sync([recap]);
    expect(phone.scheduled, [42, -17]);
    await store.setPhonePreference(VehicleAlertKind.monthlyRecap, true);
    await sync([recap]);
    final alarm = phone.scheduled.singleWhere(isVehicleUpdateNotificationId);
    await DocumentPhoneReminders(phone).sync(
      store: DocumentExpiryStore(db, 'owner'),
      userId: 'owner',
      sources: const [],
      vehiclesReady: true,
      licenseReady: true,
      leadDays: 30,
      allowed: true,
      locale: const Locale('en'),
      isCurrent: () => true,
      now: date,
    );
    expect(phone.scheduled, contains(alarm));
    await store.setPhonePreference(VehicleAlertKind.monthlyRecap, false);
    await sync([recap]);
    expect(phone.scheduled, [42]);
  });

  test('feed deduplicates recalculation and keeps the read status', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = VehicleAlertStore(db, 'owner');
    final now = DateTime(2027, 1, 1, 10);
    final recap = VehicleAlertPlan([
      data(expenses: [cost('a', 'MMK', 1)]),
    ], now).alerts().single;
    await store.record([recap], now);
    await store.setStatus(recap.key, NotificationStatus.read);
    await store.record([recap], now);
    expect(
      (await store.watchEvents().first).single.status,
      NotificationStatus.read,
    );
    expect(await VehicleAlertStore(db, 'other').watchEvents().first, isEmpty);
  });
  test('new fuel and odometer records cancel their previous phone alarms', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = VehicleAlertStore(db, 'owner');
    final phone = NoopLocalNotificationClient();
    final service = VehiclePhoneAlerts(phone);
    final old = VehicleAlertPlan([
      data(fuel: [fill(1, 100), fill(6, 200), fill(12, 300), fill(19, 400)], plans: [plan]),
    ], DateTime(2026, 12, 20)).alerts();
    Future<void> sync(DateTime now, List<VehicleAlert> alerts) => service.sync(
      alerts: alerts, enabled: {VehicleAlertKind.estimatedRefuel, VehicleAlertKind.updateOdometer},
      store: store, userId: 'owner', locale: const Locale('en'), now: now,
      isCurrent: () => true,
    );
    await sync(DateTime(2026, 12, 20), old);
    final previous = phone.scheduled.toSet();
    expect(previous, hasLength(2));
    final newer = VehicleAlertPlan([
      data(
        fuel: [fill(1, 100), fill(6, 200), fill(12, 300), fill(19, 400), fill(21, 420, status: 'partial')],
        plans: [plan],
      ),
    ], DateTime(2026, 12, 21)).alerts();
    await sync(DateTime(2026, 12, 21), newer);
    expect(phone.scheduled.where(previous.contains), isEmpty);
    expect(phone.scheduled, hasLength(1));
  });

  GoogleFonts.config.allowRuntimeFetching = false;
  for (final language in ['en', 'my']) {
    for (final brightness in Brightness.values) {
      testWidgets('recap fits a narrow screen in $language $brightness', (tester) async {
        await tester.binding.setSurfaceSize(const Size(350, 700));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final today = DateTime.now();
        final month = DateTime(today.year, today.month - 1);
        final expense = Expense(
          id: 'monthly', vehicleId: car.id, category: ExpenseCategory.other,
          amount: 123456, currency: 'MMK', incurredOn: month,
          createdAt: month, updatedAt: month,
        );
        await tester.pumpWidget(ProviderScope(
          overrides: [
            vehicleAlertInputsProvider.overrideWithValue([
              data(expenses: [expense], service: [reading(month, 300)]),
            ]),
            lengthUnitProvider.overrideWithValue(MileageUnit.km),
          ],
          child: MaterialApp(
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildDcoTheme(brightness),
            home: VehicleRecapScreen(month: month.toIso8601String().substring(0, 7)),
          ),
        ));
        await tester.pumpAndSettle();
        final strings = AppLocalizations.of(tester.element(find.byType(VehicleRecapScreen)))!;
        expect(find.text(strings.vehicleRecapSpent), findsOneWidget);
        expect(find.text(strings.vehicleRecapReading), findsOneWidget);
        expect(find.textContaining('MMK'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

}
