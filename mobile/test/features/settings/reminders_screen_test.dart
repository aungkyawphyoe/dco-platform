import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/features/notifications/domain/reminder_time.dart';
import 'package:dco_mobile/features/settings/domain/entities/user_preferences.dart';
import 'package:dco_mobile/features/settings/presentation/screens/reminders_screen.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  for (final lang in ['en', 'my']) {
    testWidgets('local time picker, reset and hidden email reminders ($lang)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final s = lookupAppLocalizations(Locale(lang));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            currentUserIdProvider.overrideWithValue('owner'),
            driverOrganizationIdProvider.overrideWithValue(null),
            userPreferencesProvider.overrideWith(
              (ref) => Stream.value(UserPreferences.defaults),
            ),
            emailReminderSettingsApiProvider.overrideWith(
              (ref) => throw StateError('Unexpected email access'),
            ),
          ],
          child: MaterialApp(
            locale: Locale(lang),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: buildDcoTheme(
              lang == 'en' ? Brightness.light : Brightness.dark,
            ),
            home: const RemindersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(s.remindersEmailTitle), findsNothing);
      final scope = ProviderScope.containerOf(
        tester.element(find.byType(RemindersScreen)),
      );
      ReminderTime savedTime() => scope.read(reminderTimeProvider).requireValue;
      final tile = find.text(s.remindersBestTime);
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      final picker = find.byType(TimePickerDialog);
      expect(
        tester.widget<TimePickerDialog>(picker).initialTime,
        const TimeOfDay(hour: 9, minute: 0),
      );
      const choice = TimeOfDay(hour: 18, minute: 25);
      Navigator.of(tester.element(picker)).pop(choice);
      await tester.pumpAndSettle();
      expect(find.text(choice.format(tester.element(tile))), findsOneWidget);
      expect(savedTime().hour, 18);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      Navigator.of(tester.element(picker)).pop();
      await tester.pumpAndSettle();
      expect(savedTime().minute, 25);
      await tester.scrollUntilVisible(find.text(s.remindersReset), 260);
      await tester.pumpAndSettle();
      for (final label in [
        s.vehicleRecapPhone,
        s.estimatedRefuelPhone,
        s.odometerAlertPhone,
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      await tester.tap(find.text(s.remindersReset));
      await tester.pumpAndSettle();
      expect(
        savedTime().on(DateTime(2027)),
        ReminderTime.standard.on(DateTime(2027)),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 10));
    });
  }
}
