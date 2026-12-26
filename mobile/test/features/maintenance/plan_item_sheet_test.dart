import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/plan_item.dart';
import 'package:dco_mobile/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:dco_mobile/features/maintenance/presentation/screens/plan_item_form_screen.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'suggested_items_scope_test.dart' as fixtures;

class Repository implements MaintenanceRepository {
  Repository({bool enabled = true}) : item = _fixture(enabled);

  final PlanItem item;
  static PlanItem _fixture(bool enabled) => PlanItem(
    id: 'plan',
    vehicleId: 'car',
    name: 'Oil change',
    enabled: enabled,
    nextDueMileage: 15000,
    nextDueOn: DateTime(2026, 12, 1),
    intervalDays: 7,
    intervalDistance: 5000,
    warningDays: 9,
    warningDistance: 123,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );
  PlanItemDraft? saved;
  String? removed;
  @override
  Future<PlanItem?> getPlanItem(String id) async => item;
  @override
  Future<void> removePlanItem({
    required String userId,
    required String vehicleId,
    required String planItemId,
  }) async {
    removed = planItemId;
  }

  @override
  Future<PlanItem> addPlanItem({
    required String userId,
    required Vehicle vehicle,
    required PlanItemDraft draft,
  }) async {
    saved = draft;
    return item;
  }

  @override
  Future<PlanItem> updatePlanItem({
    required String userId,
    required Vehicle vehicle,
    required String planItemId,
    required PlanItemDraft draft,
  }) async {
    saved = draft;
    return item;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  testWidgets(
    'custom service saves overdue schedules as active with manual repeats',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = Repository();
      final vehicle = fixtures.vehicle(
        'car',
        'user',
        mileage: MileageUnit.km.toStorage(5000),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            maintenanceRepositoryProvider.overrideWithValue(repo),
            lengthUnitProvider.overrideWithValue(MileageUnit.km),
            activeVehicleProvider.overrideWith((ref) => Stream.value(vehicle)),
          ],
          child: MaterialApp(
            theme: buildDcoTheme(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showPlanItemForm(context),
                  child: const Text('Create'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      Future<void> enter(String field, String value) async {
        final input = find.byKey(Key('plan-item-$field'));
        await tester.ensureVisible(input);
        await tester.enterText(input, value);
        await tester.pumpAndSettle();
      }

      await enter('name', 'Brake check');
      await enter('mileage', '-1');
      expect(find.text('Enter a valid odometer reading.'), findsOneWidget);
      await enter('mileage', '5000');
      await enter('repeat-distance', '4500');
      expect(find.text('Due now'), findsOneWidget);
      await enter('mileage', '4000');
      expect(find.text('Overdue'), findsOneWidget);
      expect(find.text('Then every 4,500 km.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('plan-item-save')));
      await tester.pumpAndSettle();
      expect(repo.saved?.enabled, true);
      expect(repo.saved?.intervalDistance, MileageUnit.km.toStorage(4500));
      expect(repo.saved?.mileage, MileageUnit.km.toStorage(4000));
    },
  );
  for (final (locale, brightness, enabled, driver) in [
    (const Locale('en'), Brightness.light, true, false),
    (const Locale('my'), Brightness.dark, false, false),
    (const Locale('en'), Brightness.light, true, true),
  ]) {
    testWidgets('plan removal ($locale, enabled=$enabled, driver=$driver)', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = Repository(enabled: enabled);
      final vehicle = fixtures.vehicle('car', 'user');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            maintenanceRepositoryProvider.overrideWithValue(repo),
            lengthUnitProvider.overrideWithValue(MileageUnit.km),
            currentUserIdProvider.overrideWithValue(vehicle.userId),
            driverOrganizationIdProvider.overrideWithValue(
              driver ? 'org' : null,
            ),
            vehicleAccessProvider(vehicle)
                .overrideWithValue(VehicleAccess.of(vehicle, vehicle.userId)),
            activeVehicleProvider.overrideWith((ref) => Stream.value(vehicle)),
          ],
          child: MaterialApp(
            theme: buildDcoTheme(brightness),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () =>
                      showPlanItemForm(context, planItemId: 'plan'),
                  child: const Text('Edit'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      final remove = find.byKey(const Key('plan-item-remove'));
      if (driver) {
        expect(remove, findsNothing);
        return;
      }
      await tester.scrollUntilVisible(
        remove.hitTestable(),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final active = find.byKey(const Key('plan-item-active'));
      expect(tester.widget<SwitchListTile>(active).value, enabled);
      final strings = AppLocalizations.of(tester.element(active))!;
      expect(find.text(strings.servicePlanIntro), findsNothing);
      if (!enabled) {
        expect(find.text(strings.servicePlanInactive), findsOneWidget);
      }
      await tester.tap(remove);
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      final s = AppLocalizations.of(tester.element(dialog))!;
      expect(find.text(s.planItemRemoveBody), findsOneWidget);
      await tester.tap(find.text(s.cancel));
      await tester.pumpAndSettle();
      expect(repo.removed, isNull);

      await tester.tap(remove);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: dialog,
          matching: find.text(s.planItemRemoveAction),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.removed, 'plan');
      expect(find.byType(PlanItemFormScreen), findsNothing);
    });
  }
  for (final clearDate in [false, true]) {
    testWidgets(
      'routed edit uses a sheet and saves applicable repeats clearDate=$clearDate',
      (tester) async {
        final repo = Repository();
        final editing = ValueNotifier(true);
        addTearDown(editing.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              maintenanceRepositoryProvider.overrideWithValue(repo),
              lengthUnitProvider.overrideWithValue(MileageUnit.km),
              activeVehicleProvider.overrideWith(
                (ref) => Stream.value(fixtures.vehicle('car', 'user')),
              ),
            ],
            child: MaterialApp(
              theme: buildDcoTheme(Brightness.light),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: ValueListenableBuilder<bool>(
                valueListenable: editing,
                builder: (_, open, _) => Navigator(
                  pages: [
                    const MaterialPage<void>(
                      child: Scaffold(body: Text('Plan')),
                    ),
                    if (open) const PlanItemFormPage(planItemId: 'plan'),
                  ],
                  onDidRemovePage: (_) => editing.value = false,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final form = find.byType(PlanItemFormScreen);
        expect(
          ModalRoute.of(tester.element(form)),
          isA<ModalBottomSheetRoute<void>>(),
        );
        expect(find.text('Oil change'), findsOneWidget);
        if (clearDate) {
          await tester.tap(find.byKey(const Key('plan-item-clear-date')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('plan-item-repeat-time')), findsNothing);
        }
        // The footer stays usable when the keyboard reduces the sheet's space.
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await ProviderScope.containerOf(tester.element(form))
            .read(activeVehicleProvider.future);
        await tester.tap(find.byKey(const Key('plan-item-save')));
        await tester.pumpAndSettle();
        expect(repo.saved, isNotNull);
        expect(repo.saved!.timeUnit, clearDate ? null : 'days');
        expect(repo.saved!.timeCount, clearDate ? null : 7);
        expect(repo.saved!.intervalDistance, repo.item.intervalDistance);
        expect(repo.saved!.mileage, repo.item.nextDueMileage);
        expect(repo.saved!.warningDays, isNull);
        expect(repo.saved!.warningDistance, isNull);
        expect(find.byType(PlanItemFormScreen), findsNothing);
      },
    );
  }
}
