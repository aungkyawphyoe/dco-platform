import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/documents/presentation/widgets/log_attachments.dart';
import 'package:dco_mobile/features/documents/providers.dart';
import 'package:dco_mobile/features/expenses/domain/entities/expense.dart';
import 'package:dco_mobile/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:dco_mobile/features/fuel/domain/entities/fuel_catalog_type.dart';
import 'package:dco_mobile/features/fuel/domain/repositories/fuel_repository.dart';
import 'package:dco_mobile/features/fuel/presentation/screens/fuel_log_form_screen.dart';
import 'package:dco_mobile/features/fuel/providers.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/presentation/screens/register_service_screen.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/parts/providers.dart';
import 'package:dco_mobile/features/receipts/domain/receipt_handoff.dart';
import 'package:dco_mobile/features/settings/domain/entities/user_preferences.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../maintenance/suggested_items_scope_test.dart' as fixtures;

class _FuelRepo extends Mock implements FuelRepository {}

void main() {
  for (final kind in [
    ReceiptKind.refuel,
    ReceiptKind.service,
    ReceiptKind.expense,
  ]) {
    testWidgets(
      '$kind receives reviewed fields and one attachment without saving',
      (tester) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final car = fixtures.vehicle('car', 'user');
        final repo = _FuelRepo();
        final types = [
          for (final name in ['Diesel', 'Premium Diesel'])
            FuelCatalogType(
              id: name,
              userId: 'user',
              name: name,
              kind: FuelCatalogKind.liquid,
              unit: 'L',
              createdAt: DateTime(2026),
              updatedAt: DateTime(2026),
            ),
        ];
        when(() => repo.ensureDefaultFuelTypes('user'))
            .thenAnswer((_) async {});
        when(() => repo.watchFuelTypes('user', kind: FuelCatalogKind.liquid))
            .thenAnswer((_) => Stream.value(types));
        final receipt = ReceiptHandoff(
          ReceiptStore(db, 'user', null, 'car'),
          'unused',
          ReceiptDraft(
            kind: kind,
            fuelTypeId: 'Premium Diesel',
            amount: '21.125',
            unit: 'L',
            cost: '45000',
            merchant: 'North Station',
            odometer: '1000',
            odometerUnit: 'mi',
            expenseCategory: ExpenseCategory.parking,
            items: const [
              (
                description: 'Oil change',
                total: '44000',
                quantity: null,
                unitPrice: null,
              ),
            ],
            issues: const {},
          ),
          null,
          '/receipt.pdf',
        );
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            recordDatabaseProvider.overrideWithValue(db),
            currentUserIdProvider.overrideWithValue('user'),
            driverOrganizationIdProvider.overrideWithValue(null),
            activeVehicleProvider.overrideWith((ref) => Stream.value(car)),
            vehicleAccessProvider(car)
                .overrideWithValue(VehicleAccess.of(car, 'user')),
            currencyProvider.overrideWithValue(AppCurrency.mmk),
            lengthUnitProvider.overrideWithValue(MileageUnit.km),
            documentsForVehicleProvider('car')
                .overrideWith((ref) => Stream.value([])),
            vehiclePartsProvider.overrideWith((ref) => Stream.value([])),
            fuelRepositoryProvider.overrideWithValue(repo),
            matchingFuelTypesProvider.overrideWithValue(types),
            maintenancePlanProvider.overrideWith((ref) => Stream.value([])),
            maintenanceCatalogRefreshProvider.overrideWith((ref) async => true),
            suggestedItemsProvider((userId: 'user', vehicleId: 'car'))
                .overrideWith((ref) => Stream.value([])),
          ],
        );
        addTearDown(container.dispose);
        await container.read(activeVehicleProvider.future);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: ThemeData(extensions: [DcoTokens.asciiGarageLight]),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: switch (kind) {
                ReceiptKind.refuel => FuelLogEntryScreen(receipt: receipt),
                ReceiptKind.service => RegisterServiceScreen(receipt: receipt),
                _ => ExpenseFormScreen(receipt: receipt),
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        final fields = tester
            .widgetList<DcoTextField>(find.byType(DcoTextField))
            .map((w) => w.controller.text);
        expect(fields, contains('45000'));
        switch (kind) {
          case ReceiptKind.refuel:
            expect(fields, containsAll(['Premium Diesel', '21.125', '1609']));
          case ReceiptKind.service:
            expect(
              fields,
              containsAll(['Oil change', '1609', 'North Station']),
            );
            expect(find.text('44000'), findsOneWidget);
          default:
            expect(fields, containsAll(['Parking', 'North Station']));
            expect(find.text('Add receipt photo'), findsNothing);
        }
        expect(find.widgetWithText(ListTile, 'North Station'), findsOneWidget);
        expect(
          tester
              .state<LogAttachmentsState>(find.byType(LogAttachments))
              .hasChanges,
          isFalse,
        );
        expect(
          await tester.runAsync(() => db.select(db.outboxEntries).get()),
          isEmpty,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
