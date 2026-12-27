import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/core/widgets/custom_floating_nav_bar.dart';
import 'package:dco_mobile/core/widgets/dco_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  for (final brightness in Brightness.values) {
    testWidgets('flat cards and navigation in ${brightness.name} mode', (tester) async {
      final theme = buildDcoTheme(brightness);
      expect(theme.shadowColor, Colors.transparent);
      expect(theme.colorScheme.shadow, Colors.transparent);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            bottomNavigationBar: CustomFloatingNavBar(
              items: const [
                CustomNavItem(label: 'Home', icon: Icons.home),
                CustomNavItem(label: 'Settings', icon: Icons.settings),
              ],
              currentIndex: 0,
              onTap: (_) {},
            ),
            body: const Column(
              children: [
                DcoCard(child: Text('Standard')),
                DcoCard(emphasized: true, child: Text('Featured')),
                Card(child: Text('Material')),
              ],
            ),
          ),
        ),
      );

      final boxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(DcoCard),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(boxes, hasLength(2));
      for (final box in boxes) {
        final decoration = box.decoration as BoxDecoration;
        expect(decoration.boxShadow, isEmpty);
      }
      final material = tester.widget<Material>(
        find.descendant(of: find.byType(Card), matching: find.byType(Material)),
      );
      expect(material.elevation, 0);
      final navBoxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(CustomFloatingNavBar),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(navBoxes, isNotEmpty);
      for (final box in navBoxes) {
        expect((box.decoration as BoxDecoration).boxShadow, anyOf(isNull, isEmpty));
      }
    });
  }
}
