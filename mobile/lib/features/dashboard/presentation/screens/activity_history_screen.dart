import 'package:dco_mobile/features/dashboard/presentation/widgets/activity_timeline.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ActivityHistoryScreen extends ConsumerWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final active = ref.watch(activeVehicleProvider);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 16 + MediaQuery.textScalerOf(context).scale(48),
        title: Text(s.dashboardHistory),
      ),
      body: SafeArea(
        child: active.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(s.activityHistoryLoadError),
                TextButton(
                  onPressed: () => ref.invalidate(activeVehicleProvider),
                  child: Text(s.retry),
                ),
              ],
            ),
          ),
          data: (vehicle) => vehicle == null
              ? Center(child: Text(s.maintenanceNoActiveVehicle))
              : const ActivityTimeline(history: true),
        ),
      ),
    );
  }
}
