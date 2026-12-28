import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/core/units/mileage_unit.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/domain/due_calculator.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/plan_item.dart';
import 'package:dco_mobile/features/maintenance/presentation/screens/maintenance_screen.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'suggested_items_scope_test.dart' as fixtures;

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  final now = DateTime.now();
  PlanItem plan(
    String name, {
    int? days,
    double? km,
    bool enabled = true,
    bool initial = false,
  }) => PlanItem(
    id: name,
    vehicleId: 'car',
    name: name,
    enabled: enabled,
    createdAt: now,
    updatedAt: now,
    initialServiceRequired: initial,
    nextDueOn: days == null
        ? null
        : DateTime(now.year, now.month, now.day + days),
    nextDueMileage: km == null ? null : MileageUnit.km.toStorage(km),
  );
  Future<void> show(
    WidgetTester tester,
    List<PlanItem> plans, {
    bool writable = true,
    String lang = 'en',
  }) async {
    await tester.binding.setSurfaceSize(const Size(320, 812));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final vehicle = fixtures.vehicle(
      'car',
      'user',
      mileage: MileageUnit.km.toStorage(128580),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeVehicleProvider.overrideWith((ref) => Stream.value(vehicle)),
          maintenancePlanProvider.overrideWith((ref) => Stream.value(plans)),
          vehicleAccessProvider(vehicle).overrideWithValue(
            VehicleAccess.of(vehicle, 'user', writable: writable),
          ),
          lengthUnitProvider.overrideWithValue(MileageUnit.km),
          reminderThresholdsProvider.overrideWithValue(DueThresholds.defaults),
        ],
        child: MaterialApp(
          theme: buildDcoTheme(
            lang == 'en' ? Brightness.light : Brightness.dark,
          ),
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MaintenanceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('timeline orders visible services and shows both limits', (
    tester,
  ) async {
    await show(tester, [
      plan('Oil', days: 96, km: 132000),
      plan('Check', days: 6),
      plan('Late', days: -1),
      plan('Disabled', days: -2, enabled: false),
    ]);
    expect(find.text('Disabled'), findsNothing);
    expect(find.text('Overdue by 1 day'), findsOneWidget);
    expect(find.text('Due in 6 days'), findsOneWidget);
    expect(find.text('3,420 km or 96 days left'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Late')).dy,
      lessThan(tester.getTopLeft(find.text('Check')).dy),
    );
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);
    expect(find.byIcon(Icons.priority_high), findsOneWidget);
    final styles = Theme.of(tester.element(find.text('Late'))).textTheme;
    expect(tester.widget<Text>(find.text('Late')).style, styles.titleMedium);
    expect(
      tester.widget<Text>(find.text('Due in 6 days')).style?.fontSize,
      styles.titleMedium?.fontSize,
    );
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
  testWidgets('connectors leave a gap around each service icon', (
    tester,
  ) async {
    await show(tester, [
      plan('Car wash', days: 3),
      plan('Scheduled maintenance', days: 89),
      plan('Oil change', days: 94),
    ]);
    final icons = find.byType(CircleAvatar);
    expect(icons, findsNWidgets(3));
    final segments = find.byWidgetPredicate(
      (w) => w is SizedBox && w.width == 1 && w.child is ColoredBox,
    );
    expect(segments, findsNWidgets(4));
    for (var i = 0; i < 2; i++) {
      final upper = tester.getRect(icons.at(i));
      final lower = tester.getRect(icons.at(i + 1));
      final outgoing = tester.getRect(segments.at(2 * i));
      final incoming = tester.getRect(segments.at(2 * i + 1));
      expect(outgoing.topCenter, upper.bottomCenter + const Offset(0, 4));
      expect(outgoing.bottomCenter, incoming.topCenter);
      expect(incoming.bottomCenter, lower.topCenter - const Offset(0, 4));
    }
  });
  testWidgets('viewer sees today and initial service without write actions', (
    tester,
  ) async {
    await show(tester, [
      plan('Today', days: 0),
      plan('Initial', initial: true),
    ], writable: false);
    expect(find.text('Due today'), findsOneWidget);
    expect(find.text('Overdue'), findsNothing);
    expect(find.text('Initial service required'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });
  testWidgets('empty schedule offers setup to owner', (tester) async {
    await show(tester, []);
    expect(find.text('Add a plan item'), findsOneWidget);
  });
  testWidgets('Burmese dark layout fits a narrow phone', (tester) async {
    await show(tester, [
      plan('Engine and transmission inspection', days: 5, km: 129000),
    ], lang: 'my');
    expect(find.text('Engine and transmission inspection'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
