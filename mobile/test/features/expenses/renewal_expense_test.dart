import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/parts/providers.dart';
import 'package:dco_mobile/features/settings/domain/entities/user_preferences.dart';
import 'package:dco_mobile/features/settings/providers.dart';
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
    model: 'Camry',
    year: 2024,
    licensePlate: 'ABC',
    fuelType: FuelType.petrol,
    mileage: 100,
    mileageUnit: MileageUnit.km,
    archived: false,
    updatedAt: DateTime(2026),
    createdAt: DateTime(2026),
  );

  Future<void> pumpForm(WidgetTester tester, String vehicleId) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeVehicleProvider.overrideWith((ref) => Stream.value(vehicle)),
          vehicleAccessProvider(vehicle)
              .overrideWithValue(VehicleAccess.of(vehicle, 'owner')),
          driverOrganizationIdProvider.overrideWithValue(null),
          currencyProvider.overrideWithValue(AppCurrency.mmk),
          vehiclePartsProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: MaterialApp(
          theme: ThemeData(extensions: [DcoTokens.asciiGarageLight]),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: ExpenseFormScreen(
            renewal: Document(
              id: 'insurance',
              vehicleId: vehicleId,
              name: 'Liability policy',
              category: DocumentCategory.insurance,
              createdAt: DateTime(2025),
              updatedAt: DateTime(2026),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renewal suggests a category and notes but no amount', (
    tester,
  ) async {
    await pumpForm(tester, 'car');
    String value(String key) =>
        tester.widget<DcoTextField>(find.byKey(Key(key))).controller.text;
    expect(value('expense-category'), 'Insurance');
    expect(value('expense-notes'), 'Liability policy');
    expect(value('expense-amount'), isEmpty);
  });

  testWidgets('renewal on another vehicle cannot create an expense', (
    tester,
  ) async {
    await pumpForm(tester, 'other');
    expect(find.text('Different vehicle selected'), findsOneWidget);
    expect(find.byKey(const Key('expense-amount')), findsNothing);
  });
}
