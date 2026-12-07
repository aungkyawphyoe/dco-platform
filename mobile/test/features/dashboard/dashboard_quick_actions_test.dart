import 'package:dco_mobile/core/providers.dart';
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
    mileage: 100,
    mileageUnit: MileageUnit.km,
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
          await tester.binding.setSurfaceSize(const Size(375, 812));
          addTearDown(() => tester.binding.setSurfaceSize(null));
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
                vehicleAccessProvider(
                  vehicle,
                ).overrideWithValue(VehicleAccess.of(vehicle, vehicle.userId)),
                maintenancePlanProvider.overrideWith((ref) => Stream.value([])),
                maintenanceHistoryProvider.overrideWith(
                  (ref) => Stream.value([]),
                ),
                vehicleFuelLogsProvider.overrideWith((ref) => Stream.value([])),
                vehicleExpensesProvider.overrideWith((ref) => Stream.value([])),
              ],
              child: MaterialApp(
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: buildDcoTheme(brightness),
                home: const DashboardScreen(),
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
        },
      );
    }
  }
}

class _SignedOutSession extends SessionController {
  @override
  Future<Session?> build() async => null;
}
