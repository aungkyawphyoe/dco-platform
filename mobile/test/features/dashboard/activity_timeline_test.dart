import 'dart:async';

import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/core/units/money_format.dart';
import 'package:dco_mobile/core/widgets/dco_card.dart';
import 'package:dco_mobile/features/dashboard/presentation/screens/activity_history_screen.dart';
import 'package:dco_mobile/features/dashboard/presentation/widgets/activity_timeline.dart';
import 'package:dco_mobile/features/expenses/domain/entities/expense.dart';
import 'package:dco_mobile/features/expenses/providers.dart';
import 'package:dco_mobile/features/fuel/domain/entities/fuel_log.dart';
import 'package:dco_mobile/features/fuel/providers.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/service_record.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/settings/domain/entities/user_preferences.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  final date = DateTime(2026, 11, 7);
  Vehicle vehicle(String id) => Vehicle(
    id: id,
    userId: 'user',
    name: 'Car',
    make: 'Toyota',
    model: 'Corolla',
    year: 2024,
    licensePlate: id,
    fuelType: FuelType.petrol,
    mileage: 100,
    mileageUnit: MileageUnit.km,
    archived: false,
    createdAt: date,
    updatedAt: date,
  );
  final service = ServiceRecord(
    id: 'service',
    vehicleId: 'car',
    title: 'Oil change',
    servicedOn: date,
    odometer: 100,
    totalCost: 45,
    items: [],
    updatedAt: date,
    createdAt: date,
  );
  final fuel = FuelLog(
    id: 'fuel',
    userId: 'user',
    vehicleId: 'car',
    kind: FuelLogKind.refuel,
    fuelTypeId: 'premium',
    fuelTypeName: 'Premium',
    unit: 'L',
    loggedOn: date.add(const Duration(hours: 1)),
    amount: 30,
    cost: 60,
    currency: 'USD',
    updatedAt: date,
    createdAt: date,
    fillStatus: 'full',
  );
  final expenses = List.generate(
    12,
    (i) => Expense(
      id: 'expense$i',
      vehicleId: 'car',
      category: ExpenseCategory.parking,
      amount: 5,
      incurredOn: date.subtract(Duration(days: i + 1)),
      updatedAt: date,
      createdAt: date,
    ),
  );
  Future<void> pump(
    WidgetTester tester, {
    ServiceRecord? serviceOverride,
    Stream<Vehicle?>? vehicles,
    double height = 1800,
    bool empty = false,
    bool error = false,
    bool standalone = false,
    Brightness brightness = Brightness.light,
    String language = 'en',
  }) async {
    tester.view.physicalSize = Size(375, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: SingleChildScrollView(child: ActivityTimeline()),
          ),
        ),
        GoRoute(
          path: AppRoutes.activityHistory,
          builder: (_, _) => const ActivityHistoryScreen(),
        ),
        for (final path in [
          '/expenses/expense11',
          '/dashboard/fuel/fuel',
          '/maintenance/history/service',
          '/expenses/expense0',
        ])
          GoRoute(
            path: path,
            builder: (_, _) =>
                Scaffold(appBar: AppBar(), body: Text('Opened $path')),
          ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeVehicleProvider.overrideWith(
            (ref) => vehicles ?? Stream.value(vehicle('car')),
          ),
          maintenanceHistoryProvider.overrideWith(
            (ref) => error
                ? Stream.error(Exception('failed'))
                : Stream.value(empty ? [] : [serviceOverride ?? service]),
          ),
          vehicleFuelLogsProvider.overrideWith(
            (ref) => Stream.value(empty ? [] : [fuel]),
          ),
          vehicleExpensesProvider.overrideWith((ref) {
            if (vehicles != null &&
                ref.watch(activeVehicleProvider).valueOrNull?.id == 'other') {
              return Stream.value([]);
            }
            return Stream.value(
              empty
                  ? []
                  : [
                      for (final source in [
                        (
                          id: service.id,
                          category: ExpenseCategory.maintenance,
                          amount: service.totalCost,
                        ),
                        (
                          id: fuel.id,
                          category: ExpenseCategory.fuel,
                          amount: fuel.cost,
                        ),
                      ])
                        Expense(
                          id: source.id,
                          vehicleId: 'car',
                          category: source.category,
                          amount: source.amount,
                          incurredOn: date,
                          updatedAt: date,
                          createdAt: date,
                        ),
                      if (standalone)
                        Expense(
                          id: 'standalone',
                          vehicleId: 'car',
                          category: ExpenseCategory.maintenance,
                          notes: 'Separate car wash',
                          amount: service.totalCost,
                          incurredOn: date,
                          updatedAt: date,
                          createdAt: date,
                        ),
                      ...expenses,
                    ],
            );
          }),
          currencyProvider.overrideWith((ref) => const AppCurrency('MYR')),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: buildDcoTheme(brightness),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'multi-line service uses the job title with the whole job total',
    (tester) async {
      await pump(
        tester,
        serviceOverride: ServiceRecord(
          id: 'service',
          vehicleId: 'car',
          title: 'car wash at tea shop',
          servicedOn: date,
          odometer: 100,
          totalCost: 7000,
          items: const [
            ServiceLine(id: 'mileage', name: 'Mileage Update', lineCost: 0),
            ServiceLine(id: 'wash', name: 'Car Wash', lineCost: 7000),
          ],
          updatedAt: date,
          createdAt: date,
        ),
      );
      final row = find.byKey(const ValueKey('/maintenance/history/service'));
      expect(
        find.descendant(of: row, matching: find.text('car wash at tea shop')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('7K MMK')),
        findsOneWidget,
      );
      expect(find.text('Mileage Update'), findsNothing);
      expect(find.text('Car Wash'), findsNothing);
    },
  );

  testWidgets('combines, sorts and caps ten rows without a card', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('/expenses/service')), findsNothing);
    expect(find.byKey(const ValueKey('/expenses/fuel')), findsNothing);
    expect(find.byType(DcoCard), findsNothing);
    expect(find.byType(Divider), findsNWidgets(9));
    expect(find.byKey(const ValueKey('/expenses/expense7')), findsOneWidget);
    expect(find.byKey(const ValueKey('/expenses/expense8')), findsNothing);
    expect(
      tester.getTopLeft(find.text('Full tank - Premium')).dy,
      lessThan(tester.getTopLeft(find.text('Oil change')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Oil change')).dy,
      lessThan(
        tester.getTopLeft(find.byKey(const ValueKey('/expenses/expense0'))).dy,
      ),
    );
    expect(find.text('45 MMK'), findsOneWidget);
    expect(find.text(MoneyFormat.labeled(60, 'USD')), findsOneWidget);
    expect(find.text('5 MMK'), findsNWidgets(8));
    expect(tester.takeException(), isNull);
  });
  for (final route in [
    '/dashboard/fuel/fuel',
    '/maintenance/history/service',
    '/expenses/expense0',
  ]) {
    testWidgets('opens $route', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(ValueKey(route)));
      await tester.pumpAndSettle();
      expect(find.text('Opened $route'), findsOneWidget);
    });
  }
  testWidgets(
    'keeps standalone expenses with matching category, date and amount',
    (tester) async {
      await pump(tester, standalone: true);
      expect(find.text('Separate car wash'), findsOneWidget);
      expect(find.text('Oil change'), findsOneWidget);
      expect(find.byKey(const ValueKey('/expenses/service')), findsNothing);
      expect(find.byType(Divider), findsNWidgets(9));
    },
  );
  testWidgets(
    'See more opens monthly history and keeps position across details',
    (tester) async {
      await pump(tester, height: 600);
      await tester.tap(find.text('See more'));
      await tester.pumpAndSettle();
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Oil change'), findsOneWidget);
      expect(find.byType(DcoCard), findsNothing);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.byKey(const ValueKey('/expenses/service')), findsNothing);
      expect(find.byKey(const ValueKey('/expenses/fuel')), findsNothing);
      final oldest = find.byKey(const ValueKey('/expenses/expense11'));
      await tester.scrollUntilVisible(oldest, 240);
      await tester.pumpAndSettle();
      expect(find.text('October 2026'), findsOneWidget);
      final position = tester.getTopLeft(oldest);
      await tester.tap(oldest);
      await tester.pumpAndSettle();
      expect(find.text('Opened /expenses/expense11'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(oldest), position);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Recent Activity'), findsOneWidget);
      expect(oldest, findsNothing);
    },
  );

  testWidgets(
    'updates monthly groups and records when the active vehicle changes',
    (tester) async {
      final vehicles = StreamController<Vehicle?>();
      addTearDown(vehicles.close);
      vehicles.add(vehicle('car'));
      await pump(tester, vehicles: vehicles.stream);
      await tester.tap(find.text('See more'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('/expenses/expense11')), findsOneWidget);
      expect(find.text('October 2026'), findsOneWidget);
      vehicles.add(vehicle('other'));
      await tester.pumpAndSettle();
      expect(find.text('October 2026'), findsNothing);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.byKey(const ValueKey('/expenses/expense11')), findsNothing);
    },
  );

  testWidgets('odometer entries show distance instead of cost', (tester) async {
    await pump(
      tester,
      serviceOverride: ServiceRecord(
        id: 'service',
        vehicleId: 'car',
        title: 'Reading',
        servicedOn: date,
        isReading: true,
        odometer: MileageUnit.km.toStorage(84520),
        totalCost: 0,
        items: const [],
        updatedAt: date,
        createdAt: date,
      ),
    );
    expect(find.text('Odometer reading'), findsOneWidget);
    expect(find.text('84,520 km'), findsOneWidget);
  });

  testWidgets('empty guidance', (tester) async {
    await pump(tester, empty: true);
    expect(find.text('No activity yet'), findsOneWidget);
    expect(find.text('See more'), findsNothing);
    expect(find.byType(DcoCard), findsNothing);
  });
  testWidgets('failure offers retry', (tester) async {
    await pump(tester, error: true);
    expect(find.text('Could not load recent activity'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
  testWidgets('dark Burmese narrow layout with larger text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, brightness: Brightness.dark, language: 'my');
    expect(find.byType(Divider), findsNWidgets(9));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('နောက်ထပ်ကြည့်ရန်'));
    await tester.pumpAndSettle();
    expect(find.text('မှတ်တမ်း'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
