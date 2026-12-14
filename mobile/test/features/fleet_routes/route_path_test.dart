import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:dco_mobile/features/fleet_routes/route_path.dart';

void main() {
  List<RoutePoint> route(double bend) => plannedPoints({
    'path': [
      {'lat': 16, 'lng': 96, 'stop_id': 'a'},
      {'lat': 16.5, 'lng': bend},
      {'lat': 17, 'lng': 97, 'stop_id': 'b'},
    ],
  });
  test('different roads between the same stops stay distinct offline', () {
    const size = Size(300, 196);
    final first = projectPath(route(96.1), size);
    final second = projectPath(route(96.8), size);
    expect(first.first, second.first);
    expect(first.last, second.last);
    expect(first[1].dx, lessThan(second[1].dx));
    expect(first.first.dy, greaterThan(first.last.dy));
  });
  for (final lang in ['en', 'my']) {
    testWidgets('offline and legacy previews in $lang', (tester) async {
      Future<void> pump(List<RoutePoint> points) => tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: lang == 'my' ? ThemeData.dark() : ThemeData.light(),
          home: Scaffold(
            body: SizedBox(
              width: 260,
              child: RoutePathPreview(points: points, destination: 'Depot'),
            ),
          ),
        ),
      );
      await pump(plannedPoints({}));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);
      await pump(route(96.2));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.textContaining('Depot'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.format_list_numbered));
      await tester.pumpAndSettle();
      expect(find.text('16.5, 96.2'), findsOneWidget);
    });
  }
}
