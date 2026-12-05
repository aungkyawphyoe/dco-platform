import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'expense_stats_screen.dart';
import 'fuel_stats_screen.dart';
import 'maintenance_stats_screen.dart';

enum StatsReportTab {
  expense,
  maintenance,
  fuel;

  String label(AppLocalizations strings) => switch (this) {
    expense => strings.expenseStatsTitle,
    maintenance => strings.maintenanceStatsTitle,
    fuel => strings.fuelStatsTitle,
  };

  Widget get content => switch (this) {
    expense => const ExpenseStatsScreen(),
    maintenance => const MaintenanceStatsScreen(),
    fuel => const FuelStatsScreen(),
  };
}

class StatsReportScreen extends ConsumerStatefulWidget {
  const StatsReportScreen({
    super.key,
    this.initialTab = StatsReportTab.expense,
  });

  final StatsReportTab initialTab;

  @override
  ConsumerState<StatsReportScreen> createState() => _StatsReportScreenState();
}

class _StatsReportScreenState extends ConsumerState<StatsReportScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  int? _reportedIndex;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: StatsReportTab.values.length,
      initialIndex: widget.initialTab.index,
      vsync: this,
    )..addListener(_reportSelection);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reportSelection();
    });
  }

  void _reportSelection() {
    if (_tabs.indexIsChanging || _reportedIndex == _tabs.index) return;
    _reportedIndex = _tabs.index;
    ref.read(analyticsProvider).track(AnalyticsEvent.statsOpened, {
      'screen': StatsReportTab.values[_tabs.index].name,
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.statsReportTitle),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            for (final tab in StatsReportTab.values)
              Tab(text: tab.label(strings)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [for (final tab in StatsReportTab.values) tab.content],
      ),
    );
  }
}
