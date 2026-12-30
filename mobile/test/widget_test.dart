import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/app.dart';
import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/config/app_config.dart';
import 'package:dco_mobile/core/gating/license_store.dart';
import 'package:dco_mobile/core/gating/providers.dart';
import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/notifications/local_notification_client.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/router/app_router.dart';
import 'package:dco_mobile/core/router/app_shell.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/core/widgets/custom_floating_nav_bar.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/storage/memory_token_store.dart';
import 'package:dco_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:dco_mobile/features/auth/presentation/session_controller.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/notifications/domain/entities/notification.dart';
import 'package:dco_mobile/features/notifications/providers.dart';
import 'package:dco_mobile/features/notifications/presentation/screens/notification_feed_screen.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/analytics/recording_analytics_sink.dart';

class _UnavailableTokenStore extends MemoryTokenStore {
  bool unavailable = true;

  @override
  Future<String?> readRefreshToken() async {
    if (unavailable) throw StateError('Storage unavailable');
    return super.readRefreshToken();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<AppDatabase> pumpApp(
    WidgetTester tester,
    MemoryTokenStore tokens, {
    Analytics analytics = const Analytics(),
  }) async {
    final database = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          analyticsProvider.overrideWithValue(analytics),
          appConfigProvider.overrideWithValue(
            const AppConfig(
              apiBaseUrl: 'http://localhost:8080/v1',
              jwtOwnerAud: 'dco-owner',
              mockAuth: true,
              analyticsEnabled: false,
            ),
          ),
          tokenStoreProvider.overrideWithValue(tokens),
          licenseStoreProvider.overrideWithValue(MemoryLicenseStore()),
          licenseKeyringProvider.overrideWith((ref) async => const []),
          appDatabaseProvider.overrideWithValue(database),
          localNotificationClientProvider.overrideWithValue(
            NoopLocalNotificationClient(),
          ),
          localeProvider.overrideWithValue(const Locale('en')),
        ],
        child: const DcoApp(),
      ),
    );

    await tester.pumpAndSettle();

    return database;
  }

  testWidgets('failed startup stays on splash until session restore retries', (
    tester,
  ) async {
    final tokens = _UnavailableTokenStore();
    final database = await pumpApp(tester, tokens);
    addTearDown(database.close);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('A home for your car'), findsNothing);

    tokens.unavailable = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('A home for your car'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  Future<AppDatabase> pumpSignedInApp(
    WidgetTester tester, {
    Analytics analytics = const Analytics(),
  }) async {
    final database = await pumpApp(
      tester,
      MemoryTokenStore(),
      analytics: analytics,
    );
    expect(find.text('A home for your car'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'owner@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password12');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    return database;
  }

  String containerRoute(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DcoApp)))
          .read(goRouterProvider)
          .routerDelegate
          .currentConfiguration
          .last
          .matchedLocation;

  testWidgets(
    'failed sign-in retains the form and displays localized feedback',
    (tester) async {
      final database = await pumpSignedInApp(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(DcoApp)),
      );
      await container.read(sessionControllerProvider.notifier).signOut();
      await tester.pumpAndSettle();
      expect(find.text('A home for your car'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'owner@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'wrong-password');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(
        container
            .read(goRouterProvider)
            .routerDelegate
            .currentConfiguration
            .last
            .matchedLocation,
        AppRoutes.login,
      );
      expect(
        find.text('Your email, username, or password is incorrect.'),
        findsWidgets,
      );
      expect(find.byType(TextField), findsNWidgets(2));
      await tester.pumpWidget(const SizedBox());
      await database.close();
    },
  );

  testWidgets('floating navigation switches tabs', (tester) async {
    final router = GoRouter(
      initialLocation: '/garage',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => AppShell(navigationShell: shell),
          branches: [
            for (final path in [
              '/garage',
              '/maintenance',
              '/expenses',
              '/more',
            ])
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: path,
                    builder: (_, _) => Center(child: Text('Page $path')),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue(null),
          driverOrganizationIdProvider.overrideWithValue(null),
          activeVehicleProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: MaterialApp.router(
          theme: buildDcoTheme(Brightness.light),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final navigation = find.byType(CustomFloatingNavBar);
    expect(tester.widget<CustomFloatingNavBar>(navigation).items, hasLength(4));
    expect(tester.widget<CustomFloatingNavBar>(navigation).currentIndex, 0);

    await tester.tap(
      find.descendant(
        of: navigation,
        matching: find.byIcon(Icons.build_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<CustomFloatingNavBar>(navigation).currentIndex, 1);
    expect(find.text('Page /maintenance'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: navigation,
        matching: find.byIcon(Icons.directions_car_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Page /garage'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tracks dashboard and garage once per visible visit', (
    tester,
  ) async {
    final sink = RecordingAnalyticsSink();
    final database = await pumpSignedInApp(tester, analytics: Analytics(sink));
    final router = ProviderScope.containerOf(
      tester.element(find.byType(DcoApp)),
    ).read(goRouterProvider);
    final visits = sink.events
        .map((event) => event.$1)
        .where((name) => name == 'dashboard_opened' || name == 'garage_opened');
    expect(visits, ['dashboard_opened']);

    router.refresh();
    await tester.pumpAndSettle();
    router.push(AppRoutes.garage);
    await tester.pumpAndSettle();
    expect(containerRoute(tester), AppRoutes.garage);
    router.refresh();
    await tester.pumpAndSettle();
    router.push(AppRoutes.vehicleNew);
    await tester.pumpAndSettle();
    expect(containerRoute(tester), AppRoutes.vehicleNew);
    expect(visits, ['dashboard_opened', 'garage_opened']);

    router.pop();
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    router.go(AppRoutes.maintenance);
    await tester.pumpAndSettle();
    router.go(AppRoutes.dashboard);
    await tester.pumpAndSettle();
    expect(visits, [
      'dashboard_opened',
      'garage_opened',
      'garage_opened',
      'dashboard_opened',
      'dashboard_opened',
    ]);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
    await database.close();
  });

  testWidgets('sign in to dashboard via mock sign in', (tester) async {
    final database = await pumpSignedInApp(tester);

    expect(find.text('Register a vehicle'), findsWidgets);

    await tester.tap(find.byKey(const Key('register-vehicle-cta')));
    await tester.pumpAndSettle();

    Future<void> fill(String key, String value) async {
      final field = find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.enterText(field, value);
    }

    await fill('vehicle-name', 'Daily Driver');
    await fill('vehicle-year', '2022');
    await fill('vehicle-make', 'Toyota');
    await fill('vehicle-model', 'Camry');
    await fill('vehicle-plate', 'ABC123');
    await fill('vehicle-mileage', '45230');
    await tester.ensureVisible(find.text('Petrol'));
    await tester.tap(find.text('Petrol'));
    await tester.ensureVisible(find.byKey(const Key('vehicle-save')));
    await tester.tap(find.byKey(const Key('vehicle-save')));
    await tester.pumpAndSettle();

    expect(find.text('Maintenance Plan'), findsOneWidget);
    expect(find.text('No plan items yet'), findsOneWidget);
    expect(find.text('Mileage Update'), findsNothing);
    expect(find.text('Routine'), findsNothing);
    expect(find.byKey(const Key('maintenance-plan-done')), findsOneWidget);

    await tester.tap(find.byKey(const Key('maintenance-plan-done')));
    await tester.pumpAndSettle();

    expect(containerRoute(tester), AppRoutes.dashboard);
    expect(
      ProviderScope.containerOf(
        tester.element(find.byType(DcoApp)),
      ).read(activeVehicleProvider).valueOrNull?.name,
      'Daily Driver',
    );
    expect(find.byKey(const Key('register-vehicle-cta')), findsNothing);

    await database.delete(database.planItemRecords).go();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DcoApp)),
    );
    container.read(goRouterProvider).push(AppRoutes.maintenancePlan);
    await tester.pumpAndSettle();

    expect(find.text('No plan items yet'), findsOneWidget);
    expect(find.text('Mileage Update'), findsNothing);
    expect(find.text('Routine'), findsNothing);
    expect(find.byKey(const Key('maintenance-plan-done')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await database.close();
  });

  testWidgets(
    'recent maintenance details preserve the active vehicle and allow dismissal',
    (tester) async {
      final database = await pumpSignedInApp(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(DcoApp)),
      );

      final userId = container
          .read(sessionControllerProvider)
          .valueOrNull!
          .user
          .id;
      final vehicle = await container
          .read(vehicleRepositoryProvider)
          .add(
            userId: userId,
            draft: const VehicleDraft(
              name: 'Weekend Car',
              nickname: 'Daily Car',
              make: 'Toyota',
              model: 'Camry',
              year: 2022,
              licensePlate: 'XYZ789',
              fuelType: FuelType.petrol,
              mileage: 12000,
            ),
          );

      final active = await container
          .read(vehicleRepositoryProvider)
          .add(
            userId: userId,
            draft: const VehicleDraft(
              name: 'Active Car',
              make: 'Honda',
              model: 'Civic',
              year: 2020,
              licensePlate: 'ABC123',
              fuelType: FuelType.petrol,
              mileage: 1000,
            ),
          );
      await container
          .read(vehicleRepositoryProvider)
          .setActive(userId: userId, vehicleId: active.id);

      await container
          .read(notificationRepositoryProvider)
          .recordDue(
            userId: userId,
            vehicleId: vehicle.id,
            planItemId: 'plan-1',
            cycleKey: 'plan-1::cycle-1',
            title: 'Oil change due',
            body: 'Due in 30 days',
            dueReason: NotificationDueReason.date,
          );

      container.read(goRouterProvider).push(AppRoutes.notifications);
      await tester.pumpAndSettle();

      final feed = find.byType(NotificationFeedScreen);
      final feedTile = find.descendant(
        of: feed,
        matching: find.byType(ListTile),
      );

      expect(
        find.descendant(of: feed, matching: find.text('Oil change due')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: feed, matching: find.text('Daily Car')),
        findsOneWidget,
      );

      await tester.tap(find.text('Oil change due'));
      await tester.pumpAndSettle();
      expect(find.text('Notification details'), findsOneWidget);
      expect(find.text('Daily Car'), findsOneWidget);
      expect(find.text('Due in 30 days'), findsOneWidget);
      expect(container.read(activeVehicleProvider).valueOrNull?.id, active.id);
      final alerts = container.read(notificationsProvider).valueOrNull!;
      expect(alerts.single.status, NotificationStatus.read);
      await tester.pageBack();
      await tester.pumpAndSettle();

      final dxBefore = tester.getTopLeft(feedTile).dx;
      await tester.drag(feedTile, const Offset(-400, 0));
      await tester.pumpAndSettle();
      final dxAfter = tester.getTopLeft(feedTile).dx;
      expect(dxAfter, lessThan(dxBefore - 40));

      expect(find.byTooltip('Mark done'), findsNothing);
      await tester.tap(find.byTooltip('Dismiss'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: feed, matching: find.text('Restore')),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      await database.close();
    },
  );
}
