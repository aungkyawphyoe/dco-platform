import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/core/widgets/dco_card.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/service_record.dart';
import 'package:dco_mobile/features/maintenance/presentation/widgets/service_history_list.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  final date = DateTime(2026, 11, 2);
  final records = [
    for (var i = 0; i < 3; i++)
      ServiceRecord(
        id: 'job$i',
        vehicleId: 'car',
        title: 'Service $i',
        servicedOn: date.subtract(Duration(days: i)),
        odometer: i == 2 ? null : 100,
        workshopName: i == 0 ? 'City Garage' : null,
        totalCost: i == 1 ? 0 : 7000,
        isReading: i == 1,
        items: const [],
        updatedAt: date,
        createdAt: date,
      ),
  ];

  for (final brightness in Brightness.values) {
    testWidgets('monthly service timeline and detail links in $brightness', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(340, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                const Scaffold(body: ServiceHistoryList(vehicleId: 'car')),
          ),
          for (final record in records)
            GoRoute(
              path: AppRoutes.serviceDetail(record.id),
              builder: (_, _) => Scaffold(body: Text('Opened ${record.id}')),
            ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            maintenanceHistoryForVehicleProvider('car')
                .overrideWith((ref) => Stream.value(records)),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            theme: buildDcoTheme(brightness),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DcoCard), findsNothing);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('October 2026'), findsOneWidget);
      expect(find.byType(Divider), findsOneWidget);
      expect(find.byIcon(Icons.build_outlined), findsNWidgets(2));
      expect(find.byIcon(Icons.speed_outlined), findsOneWidget);
      expect(find.textContaining('161 km  ·  City Garage'), findsOneWidget);
      expect(find.text('7K MMK'), findsNWidgets(2));
      expect(find.text('161 km'), findsOneWidget);
      expect(find.text('0 MMK'), findsNothing);
      for (final record in records.take(2)) {
        await tester.tap(
          find.byKey(ValueKey(AppRoutes.serviceDetail(record.id))),
        );
        await tester.pumpAndSettle();
        expect(find.text('Opened ${record.id}'), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
      }
    });
  }
}
