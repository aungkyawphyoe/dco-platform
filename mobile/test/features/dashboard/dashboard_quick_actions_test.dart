import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/widgets/dco_card.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/features/auth/domain/entities/session.dart';
import 'package:dco_mobile/features/auth/presentation/session_controller.dart';
import 'package:dco_mobile/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:dco_mobile/features/dashboard/presentation/widgets/quick_actions_grid.dart';
import 'package:dco_mobile/features/expenses/providers.dart';
import 'package:dco_mobile/features/fuel/providers.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  final vehicle = Vehicle(
    id: 'car',
    userId: 'owner',
    name: 'Car',
    make: 'Toyota',
    model: 'Corolla',
    year: 2024,
    licensePlate: 'ABC',
    fuelType: FuelType.petrol,
    mileage: MileageUnit.km.toStorage(999999),
    mileageUnit: MileageUnit.km,
    vin: '94E342CF1ABA53F28',
    archived: false,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  for (final driver in [false, true]) {
    for (final (locale, brightness) in [
      (const Locale('en'), Brightness.light),
      (const Locale('my'), Brightness.dark),
    ]) {
      testWidgets(
        '${driver ? 'Driver' : 'Personal'} quick actions in $locale',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(350, 812));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          final writable = StateProvider((ref) => true);
          final router = GoRouter(
            routes: [
              GoRoute(path: '/', builder: (_, _) => const DashboardScreen()),
              GoRoute(
                path: AppRoutes.documents,
                builder: (_, _) =>
                    const Scaffold(body: Text('Vehicle documents')),
              ),
              GoRoute(
                path: AppRoutes.maintenanceRegister,
                builder: (_, state) => Scaffold(
                  body: Text(
                    'Reading for ${state.uri.queryParameters['reading']}',
                  ),
                ),
              ),
            ],
          );
          addTearDown(router.dispose);
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sessionControllerProvider.overrideWith(_SignedOutSession.new),
                activeVehicleProvider.overrideWith(
                  (ref) => Stream.value(vehicle),
                ),
                driverOrganizationIdProvider.overrideWithValue(
                  driver ? 'org' : null,
                ),
                vehicleAccessProvider(vehicle).overrideWith(
                  (ref) => VehicleAccess.of(
                    vehicle,
                    vehicle.userId,
                    writable: ref.watch(writable),
                  ),
                ),
                maintenancePlanProvider.overrideWith((ref) => Stream.value([])),
                maintenanceHistoryProvider.overrideWith(
                  (ref) => Stream.value([]),
                ),
                vehicleFuelLogsProvider.overrideWith((ref) => Stream.value([])),
                vehicleExpensesProvider.overrideWith((ref) => Stream.value([])),
              ],
              child: MaterialApp.router(
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: buildDcoTheme(brightness),
                routerConfig: router,
              ),
            ),
          );
          await tester.pumpAndSettle();

          final grid = find.byType(QuickActionsGrid);
          final strings = AppLocalizations.of(tester.element(grid))!;
          final tiles = find.descendant(
            of: grid,
            matching: find.byWidgetPredicate(
              (w) => w is InkWell && w.onTap != null,
            ),
          );
          expect(
            find.descendant(
              of: grid,
              matching: find.text(strings.dashboardLogService),
            ),
            findsNothing,
          );
          expect(
            find.descendant(
              of: grid,
              matching: find.text(strings.tripLogTitle),
            ),
            findsOneWidget,
          );
          expect(tiles, findsNWidgets(driver ? 8 : 4));
          final rows = {
            for (var index = 0; index < tiles.evaluate().length; index++)
              tester.getTopLeft(tiles.at(index)).dy,
          };
          expect(rows, hasLength(driver ? 2 : 1));
          expect(
            find.descendant(of: grid, matching: find.byType(DcoCard)),
            findsNothing,
          );
          final photo = find.descendant(
            of: find.byType(ListView),
            matching: find.byIcon(Icons.directions_car_outlined),
          );
          expect(
            tester.getCenter(photo).dx,
            lessThan(tester.getTopLeft(find.text(vehicle.licensePlate)).dx),
          );
          expect(
            tester.getBottomLeft(photo).dy,
            lessThan(tester.getTopLeft(find.text('999,999 km')).dy),
          );
          final reading = find.text(strings.odometerReadingAction);
          expect(find.descendant(of: grid, matching: reading), findsNothing);
          expect(reading, findsOneWidget);
          final documents = find.descendant(
            of: grid,
            matching: find.text(strings.drawerDocuments),
          );
          expect(documents, findsOneWidget);
          expect(
            find.descendant(of: tiles.at(1), matching: documents),
            findsOneWidget,
          );
          expect(find.text(vehicle.vin!), findsNothing);
          final noPlan = find.text(strings.dashboardNoPlanItemsYet);
          await tester.scrollUntilVisible(
            noPlan,
            150,
            scrollable: find.byType(Scrollable).first,
          );
          expect(noPlan, findsOneWidget);
          expect(
            find.ancestor(of: noPlan, matching: find.byType(DcoCard)),
            findsNothing,
          );
          await tester.drag(find.byType(ListView).first, const Offset(0, 1200));
          await tester.pumpAndSettle();
          expect(
            tester.getCenter(reading).dy,
            lessThan(tester.getTopLeft(grid).dy),
          );
          expect(find.text('999,999 km'), findsOneWidget);
          final access = ProviderScope.containerOf(tester.element(grid))
              .read(writable.notifier);
          access.state = false;
          await tester.pumpAndSettle();
          expect(reading, findsNothing);
          expect(tiles, findsNWidgets(driver ? 8 : 4));
          await tester.tap(documents);
          await tester.pumpAndSettle();
          expect(find.text('Vehicle documents'), findsOneWidget);
          router.pop();
          await tester.pumpAndSettle();
          access.state = true;
          await tester.pumpAndSettle();
          expect(reading, findsOneWidget);
          expect(tiles, findsNWidgets(driver ? 8 : 4));
          await tester.binding.setSurfaceSize(const Size(320, 812));
          tester.platformDispatcher.textScaleFactorTestValue = 1.5;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            documents,
            150,
            scrollable: find.byType(Scrollable).first,
          );
          expect(documents, findsOneWidget);
          await tester.scrollUntilVisible(
            reading,
            -150,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          await tester.tap(reading);
          await tester.pumpAndSettle();
          expect(find.text('Reading for car'), findsOneWidget);
        },
      );
    }
  }
}

class _SignedOutSession extends SessionController {
  @override
  Future<Session?> build() async => null;
}
