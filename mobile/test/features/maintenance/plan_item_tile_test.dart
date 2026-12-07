import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/features/maintenance/domain/due_calculator.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/plan_item.dart';
import 'package:dco_mobile/features/maintenance/presentation/widgets/plan_item_tile.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'suggested_items_scope_test.dart' as fixtures;

void main() {
  for (final (language, brightness) in [
    ('en', Brightness.light),
    ('my', Brightness.dark),
  ]) {
    testWidgets('hides progress when a plan is disabled ($language)', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final now = DateTime(2026, 12, 7);
      final vehicle = fixtures.vehicle('car', 'user');
      final item = PlanItem(
        id: 'plan',
        vehicleId: vehicle.id,
        name: 'Oil change',
        enabled: true,
        intervalDistance: 1000,
        nextDueMileage: 500,
        createdAt: now,
        updatedAt: now,
      );

      Future<void> showPlan(PlanItem plan) => tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildDcoTheme(brightness),
          home: Scaffold(
            body: PlanItemTile(
              item: plan,
              vehicle: vehicle,
              now: now,
              thresholds: DueThresholds.defaults,
            ),
          ),
        ),
      );

      final progress = find.byType(LinearProgressIndicator);
      await showPlan(item);
      expect(tester.widget<LinearProgressIndicator>(progress).value, 0.5);

      await showPlan(item.copyWith(enabled: false, clearNextDueMileage: true));
      expect(find.text('Disabled'), findsOneWidget);
      expect(progress, findsNothing);

      await showPlan(item);
      expect(tester.widget<LinearProgressIndicator>(progress).value, 0.5);
    });
  }
}
