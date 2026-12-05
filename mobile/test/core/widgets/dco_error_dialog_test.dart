import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/core/widgets/dco_error_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('date and time dialogs keep their selection behavior', (
    tester,
  ) async {
    final initialDate = DateTime(2026, 12, 5);
    const initialTime = TimeOfDay(hour: 11, minute: 45);
    DateTime? date;
    TimeOfDay? time;
    final theme = buildDcoTheme(Brightness.light);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                OutlinedButton(
                  onPressed: () async {
                    date = await showDatePicker(
                      context: context,
                      initialDate: initialDate,
                      firstDate: DateTime(2026),
                      lastDate: DateTime(2027),
                    );
                  },
                  child: const Text('Date'),
                ),
                OutlinedButton(
                  onPressed: () async {
                    time = await showTimePicker(
                      context: context,
                      initialTime: initialTime,
                    );
                  },
                  child: const Text('Time'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(date, initialDate);

    await tester.tap(find.text('Time'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(time, initialTime);
    expect(tester.takeException(), isNull);
  });

  testWidgets('error dialog shows title and message, pops on action', (
    tester,
  ) async {
    var actionCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildDcoTheme(Brightness.dark),
        home: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDcoErrorDialog(
                  context,
                  title: 'Sync failed',
                  message: 'Check your connection and try again',
                  actionLabel: 'Retry',
                  onAction: () => actionCalled = true,
                ),
                child: const Text('trigger'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('trigger'));
    await tester.pumpAndSettle();

    expect(find.text('Sync failed'), findsOneWidget);
    expect(find.text('Check your connection and try again'), findsOneWidget);
    expect(actionCalled, isFalse);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Sync failed'), findsNothing);
    expect(actionCalled, isTrue);
  });
}
