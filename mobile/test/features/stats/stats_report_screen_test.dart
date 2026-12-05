import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/features/stats/domain/stats_period.dart';
import 'package:dco_mobile/features/stats/presentation/screens/stats_report_screen.dart';
import 'package:dco_mobile/features/stats/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<ProviderContainer> openReport(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    StatsReportTab initialTab = StatsReportTab.expense,
  }) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeVehicleProvider.overrideWith((_) => Stream.value(null)),
          vehicleAccessProvider.overrideWith(
            (_, vehicle) => VehicleAccess.of(vehicle, null),
          ),
          selectedCurrencyStateProvider.overrideWith((_) => Stream.value(null)),
          vehicleCurrencyStateProvider.overrideWith((_) => Stream.value(null)),
          expenseStatsProvider.overrideWithValue(null),
          maintenanceStatsProvider.overrideWithValue(null),
          fuelStatsProvider.overrideWithValue(null),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildDcoTheme(Brightness.light),
          home: StatsReportScreen(initialTab: initialTab),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(StatsReportScreen)),
    );
  }

  testWidgets('shows ordered scrolling tabs and keeps each report period', (
    tester,
  ) async {
    final container = await openReport(tester);
    expect(find.text('Stats Report'), findsOneWidget);
    expect(tester.widgetList<Tab>(find.byType(Tab)).map((tab) => tab.text), [
      'Expense Stats',
      'Maintenance Stats',
      'Refuel Stats',
    ]);
    final bar = tester.widget<TabBar>(find.byType(TabBar));
    expect(bar.isScrollable, isTrue);
    expect(bar.controller!.index, StatsReportTab.expense.index);

    const period = StatsPeriod(year: 2025, month: 3);
    container.read(expenseStatsPeriodProvider.notifier).state = period;
    await tester.pumpAndSettle();

    final tabStrip = find.descendant(
      of: find.byType(TabBar),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(tabStrip).position;
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.fling(tabStrip, const Offset(-160, 0), 700);
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
    await tester.ensureVisible(find.text('Refuel Stats'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refuel Stats'));
    await tester.pumpAndSettle();
    expect(bar.controller!.index, StatsReportTab.fuel.index);
    expect(container.read(fuelStatsPeriodProvider), StatsPeriod.all);

    await tester.fling(find.byType(TabBarView), const Offset(235, 0), 700);
    await tester.pumpAndSettle();
    expect(bar.controller!.index, StatsReportTab.maintenance.index);
    await tester.ensureVisible(find.text('Expense Stats'));
    await tester.tap(find.text('Expense Stats'));
    await tester.pumpAndSettle();
    expect(bar.controller!.index, StatsReportTab.expense.index);
    expect(container.read(expenseStatsPeriodProvider), period);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens a requested report on a narrow Burmese screen', (
    tester,
  ) async {
    await openReport(
      tester,
      locale: const Locale('my'),
      initialTab: StatsReportTab.fuel,
    );
    final strings = AppLocalizations.of(
      tester.element(find.byType(StatsReportScreen)),
    )!;
    expect(find.text(strings.statsReportTitle), findsOneWidget);
    expect(
      tester.widget<TabBar>(find.byType(TabBar)).controller!.index,
      StatsReportTab.fuel.index,
    );
    expect(tester.takeException(), isNull);
  });
}
