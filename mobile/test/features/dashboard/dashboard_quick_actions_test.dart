import 'package:dco_mobile/core/providers.dart';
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
            matching: find.byType(InkWell),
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
          final reading = find.text(strings.odometerReadingAction);
          final mileage = find.text('999,999 km');
          expect(tester.widget<Text>(mileage).maxLines, 1);
          expect(
            tester.getCenter(reading).dy,
            closeTo(tester.getCenter(mileage).dy, 1),
          );
          expect(
            tester.getTopLeft(reading).dx,
            greaterThan(tester.getTopLeft(mileage).dx),
          );
          final card = find
              .ancestor(of: mileage, matching: find.byType(InkWell))
              .first;
          final height = tester.getSize(card).height;
          final access = ProviderScope.containerOf(
            tester.element(grid),
          ).read(writable.notifier);
          access.state = false;
          await tester.pumpAndSettle();
          expect(reading, findsNothing);
          expect(height, lessThanOrEqualTo(tester.getSize(card).height));
          access.state = true;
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
