import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/documents/providers.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/domain/due_calculator.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/plan_item.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/notifications/data/document_expiry_store.dart';
import 'package:dco_mobile/features/notifications/expiry_providers.dart';
import 'package:dco_mobile/features/notifications/presentation/screens/notification_feed_screen.dart';
import 'package:dco_mobile/features/notifications/presentation/screens/notification_detail_screen.dart';
import 'package:dco_mobile/features/notifications/providers.dart';
import 'package:dco_mobile/features/notifications/vehicle_alert_providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../maintenance/suggested_items_scope_test.dart' show vehicle;

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  test(
    'all dated categories are tracked, with one current registration',
    () async {
      final car = vehicle('car', 'owner');
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final day = DateTime(2027, 1, 2);
      final docs = [
        for (final category in DocumentCategory.values)
          Document(
            id: category.name,
            vehicleId: car.id,
            name: category.name,
            category: category,
            expiresOn: day,
            createdAt: day,
            updatedAt: day,
          ),
        Document(
          id: 'older',
          vehicleId: car.id,
          name: 'older',
          category: DocumentCategory.registration,
          expiresOn: DateTime(2026),
          createdAt: day,
          updatedAt: day,
        ),
      ];
      final container = ProviderContainer(
        overrides: [
          documentExpiryStoreProvider.overrideWithValue(
            DocumentExpiryStore(db, 'owner'),
          ),
          myDrivingLicenseProvider.overrideWith((ref) => null),
          garageVehiclesProvider.overrideWith((ref) => Stream.value([car])),
          documentsForVehicleProvider(car.id)
              .overrideWith((ref) => Stream.value(docs)),
        ],
      );
      addTearDown(container.dispose);
      container.listen(documentExpirySourcesProvider, (_, _) {});
      await container.read(garageVehiclesProvider.future);
      await container.read(documentsForVehicleProvider(car.id).future);
      expect(
        container
            .read(documentExpirySourcesProvider)
            .tracked
            .map((item) => item.id),
        unorderedEquals(
          DocumentCategory.values.map((category) => category.name),
        ),
      );
    },
  );

  for (final language in ['en', 'my']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'document and maintenance details preserve the active vehicle in $language $brightness',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(350, 760));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          final db = AppDatabase(NativeDatabase.memory());
          addTearDown(db.close);

          final today = DateTime(2026, 12, 9);
          final activeCar = vehicle('active', 'owner');
          final otherCar = vehicle('other', 'owner');
          Document policy(String id, String name, DateTime expiry) => Document(
            id: id,
            vehicleId: otherCar.id,
            name: name,
            category: DocumentCategory.insurance,
            expiresOn: expiry,
            createdAt: today,
            updatedAt: today,
          );
          final duePolicy = policy('due', 'Insurance · family car', today);
          final futurePolicy = policy(
            'future',
            'Insurance · next year',
            DateTime(2027, 6),
          );
          final documents = StateProvider((ref) => [duePolicy, futurePolicy]);
          final plans = StateProvider<List<PlanItem>>((ref) => []);
          final router = GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const NotificationFeedScreen(),
              ),
            ],
          );
          addTearDown(router.dispose);

          final container = ProviderContainer(
            overrides: [
              vehicleAlertInputsProvider.overrideWithValue(const []),
              currentUserIdProvider.overrideWithValue('owner'),
              driverOrganizationIdProvider.overrideWithValue(null),
              documentExpiryStoreProvider.overrideWithValue(
                DocumentExpiryStore(db, 'owner'),
              ),
              notificationDayProvider.overrideWithValue(today),
              documentExpiryLeadDaysProvider.overrideWith(
                (ref) => Stream.value(30),
              ),
              documentExpiryAlertsProvider.overrideWith(
                (ref) => Stream.value([]),
              ),
              notificationsProvider.overrideWith((ref) => Stream.value([])),
              myDrivingLicenseProvider.overrideWith((ref) => null),
              activeVehicleProvider.overrideWith(
                (ref) => Stream.value(activeCar),
              ),
              garageVehiclesProvider.overrideWith(
                (ref) => Stream.value([activeCar, otherCar]),
              ),
              documentsForVehicleProvider(activeCar.id)
                  .overrideWith((ref) => Stream.value([])),
              documentsForVehicleProvider(otherCar.id)
                  .overrideWith((ref) => Stream.value(ref.watch(documents))),
              allPlanItemsProvider.overrideWith(
                (ref) => Stream.value(ref.watch(plans)),
              ),
              reminderThresholdsProvider.overrideWithValue(
                DueThresholds.defaults,
              ),
              lengthUnitProvider.overrideWithValue(MileageUnit.km),
            ],
          );
          addTearDown(container.dispose);
          await container.read(activeVehicleProvider.future);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp.router(
                locale: Locale(language),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: buildDcoTheme(brightness),
                routerConfig: router,
              ),
            ),
          );
          await tester.pumpAndSettle();
          final strings = AppLocalizations.of(
            tester.element(find.byType(NotificationFeedScreen)),
          )!;
          expect(
            find.text(strings.notificationsAttentionTitle),
            findsOneWidget,
          );
          expect(find.text(strings.notificationsRecentTitle), findsOneWidget);
          expect(find.text(duePolicy.name), findsOneWidget);
          expect(find.text(futurePolicy.name), findsNothing);
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(duePolicy.name));
          await tester.pumpAndSettle();
          expect(find.byType(NotificationDetailScreen), findsOneWidget);
          expect(find.text(duePolicy.name), findsOneWidget);
          expect(find.text(otherCar.displayName), findsOneWidget);
          expect(find.text(strings.documentFormExpiryDate), findsOneWidget);
          expect(
            container.read(activeVehicleProvider).valueOrNull?.id,
            activeCar.id,
          );

          await tester.tap(find.byType(BackButton));
          container.read(documents.notifier).state = [
            duePolicy.copyWith(expiresOn: DateTime(2027, 12, 9)),
            futurePolicy,
          ];
          await tester.pumpAndSettle();
          expect(find.text(duePolicy.name), findsNothing);
          expect(
            find.text(strings.notificationsAttentionEmpty),
            findsOneWidget,
          );

          container.read(plans.notifier).state = [
            PlanItem(
              id: 'tire',
              vehicleId: otherCar.id,
              name: 'Tire pressure',
              enabled: true,
              nextDueOn: today,
              nextDueMileage: 50,
              createdAt: today,
              updatedAt: today,
            ),
          ];
          await tester.pumpAndSettle();
          await tester.tap(find.text('Tire pressure'));
          await tester.pumpAndSettle();
          expect(find.byType(NotificationDetailScreen), findsOneWidget);
          expect(find.text(otherCar.displayName), findsOneWidget);
          expect(find.text(strings.notificationsDetailDueDate), findsOneWidget);
          expect(
            find.text(strings.notificationsDetailDueMileage),
            findsOneWidget,
          );
          expect(
            container.read(activeVehicleProvider).valueOrNull?.id,
            activeCar.id,
          );
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
          expect(find.byType(NotificationFeedScreen), findsOneWidget);
          expect(
            container.read(activeVehicleProvider).valueOrNull?.id,
            activeCar.id,
          );
        },
      );
    }
  }
}
