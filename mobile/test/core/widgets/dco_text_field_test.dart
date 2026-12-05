import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/core/widgets/dco_button.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  for (final brightness in Brightness.values) {
    for (final locale in const [Locale('en'), Locale('my')]) {
      testWidgets(
        'fields share their outline and padding in $brightness $locale',
        (tester) async {
          tester.view.physicalSize = const Size(320, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final controller = TextEditingController();
          final password = TextEditingController();
          addTearDown(controller.dispose);
          addTearDown(password.dispose);
          final theme = buildDcoTheme(brightness);

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    DcoTextField(label: 'Origin', controller: controller),
                    AuthTextField(
                      label: 'Password',
                      controller: password,
                      obscureText: true,
                      icon: Icons.lock_outline,
                      enabled: false,
                    ),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Note',
                        errorText: 'Check the note',
                      ),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: 'Work',
                      decoration: const InputDecoration(labelText: 'Purpose'),
                      onChanged: (_) {},
                      items: const [
                        DropdownMenuItem(value: 'Work', child: Text('Work')),
                      ],
                    ),
                    TextFormField(
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(labelText: 'Details'),
                    ),
                    DcoButton(label: 'Save', onPressed: () {}),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final decorations = tester
              .widgetList<InputDecorator>(find.byType(InputDecorator))
              .map((widget) => widget.decoration);
          expect(decorations.map((field) => field.labelText), [
            'Origin',
            'Password',
            'Note',
            'Purpose',
            'Details',
          ]);
          for (final field in decorations) {
            expect(
              field.enabledBorder,
              theme.inputDecorationTheme.enabledBorder,
            );
            expect(
              field.contentPadding,
              theme.inputDecorationTheme.contentPadding,
            );
            expect(
              field.focusedBorder,
              theme.inputDecorationTheme.focusedBorder,
            );
            expect(field.errorBorder, theme.inputDecorationTheme.errorBorder);
            expect(
              field.disabledBorder,
              theme.inputDecorationTheme.disabledBorder,
            );
          }
          final buttonSurface = find.descendant(
            of: find.byType(FilledButton),
            matching: find.byType(Material),
          );
          final buttonHeight = tester.getSize(buttonSurface).height;
          expect(buttonHeight, 48);
          final editableFields = find.byType(EditableText).evaluate();
          for (final field in editableFields.take(3)) {
            expect(
              InputDecorator.containerOf(field)?.size.height,
              buttonHeight,
            );
          }
          expect(
            InputDecorator.containerOf(
              tester.element(find.text('Work')),
            )?.size.height,
            buttonHeight,
          );
          expect(
            InputDecorator.containerOf(editableFields.last)?.size.height,
            greaterThan(buttonHeight),
          );
          expect(find.text('Check the note'), findsOneWidget);
          await tester.enterText(find.byType(TextField).first, 'Yangon');
          await tester.pumpAndSettle();
          expect(controller.text, 'Yangon');
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
