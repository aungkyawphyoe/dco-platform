import 'package:dco_mobile/core/config/app_config.dart';
import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/storage/memory_token_store.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/features/settings/domain/entities/user_preferences.dart';
import 'package:dco_mobile/features/settings/presentation/screens/units_formats_screen.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final driver in [false, true]) {
    testWidgets(
      'shows saved currency for ${driver ? "fleet" : "personal"} scope',
      (tester) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  apiBaseUrl: 'http://localhost:8080/v1',
                  jwtOwnerAud: 'dco-owner',
                  mockAuth: true,
                  analyticsEnabled: false,
                ),
              ),
              tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
              currentUserIdProvider.overrideWithValue('user-1'),
              appDatabaseProvider.overrideWithValue(db),
              recordDatabaseProvider.overrideWithValue(db),
              driverOrganizationIdProvider.overrideWithValue(
                driver ? 'org-1' : null,
              ),
              userPreferencesProvider.overrideWith(
                (ref) => Stream.value(UserPreferences.defaults),
              ),
              selectedCurrencyStateProvider.overrideWith(
                (ref) => Stream.value({'currency': 'USD'}),
              ),
            ],
            child: MaterialApp(
              theme: buildDcoTheme(Brightness.dark),
              home: const UnitsFormatsScreen(),
            ),
          ),
        );
        await tester.pump();
        if (driver) {
          expect(find.text('Fleet currency · USD'), findsOneWidget);
        } else {
          expect(find.text('USD · \$100.00'), findsOneWidget);
        }
      },
    );
  }
}
