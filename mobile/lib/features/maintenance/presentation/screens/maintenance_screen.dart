import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/widgets/dco_empty_state.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/domain/due_calculator.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/plan_item.dart';
import 'package:dco_mobile/features/maintenance/presentation/widgets/service_timeline_row.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MaintenanceScreen extends ConsumerWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final active = ref.watch(activeVehicleProvider);
    final plan = ref.watch(maintenancePlanProvider);
    final lengthUnit = ref.watch(lengthUnitProvider);
    final thresholds = ref.watch(reminderThresholdsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.menu, color: tokens.icon.active),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: Text(s.maintenanceTitle),
        actions: [
          IconButton(
            tooltip: s.maintenanceHistoryTooltip,
            onPressed: () => context.push(AppRoutes.serviceHistory),
            icon: Icon(Icons.work_history_outlined, color: tokens.icon.active),
          ),
        ],
      ),
      body: active.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: tokens.text.accent)),
        error: (error, _) =>
            DcoEmptyState(title: s.maintenanceLoadError, body: '$error'),
        data: (vehicle) {
          if (vehicle == null) {
            return DcoEmptyState(
              title: s.maintenanceNoActiveVehicle,
              body: s.maintenanceNoActiveVehicleBody,
            );
          }
          final access = ref.watch(vehicleAccessProvider(vehicle));
          return plan.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) =>
                DcoEmptyState(title: s.maintenanceLoadError, body: '$error'),
            data: (items) {
              final now = DateTime.now();
              PlanUrgency urgency(PlanItem item) => DueCalculator.urgency(
                item: item,
                vehicleMileage: vehicle.mileage,
                now: now,
                thresholds: thresholds,
              );
              final visible =
                  items
                      .where((item) => urgency(item) != PlanUrgency.hidden)
                      .toList()
                    ..sort(
                      (a, b) => DueCalculator.compareSoonest(
                        a,
                        b,
                        vehicle.mileage,
                        now,
                        thresholds,
                      ),
                    );
              final space = tokens.space.s4;
              return Stack(
                children: [
                  ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      space,
                      space,
                      space,
                      access.canCreate ? 160 : 96,
                    ),
                    itemCount: visible.isEmpty ? 2 : visible.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    vehicle.yearMakeModel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                                SizedBox(width: tokens.space.s4),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.speed_outlined,
                                      size: 18,
                                      color: tokens.text.secondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      MileageFormat.labeled(
                                        vehicle.mileage,
                                        lengthUnit,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: tokens.text.secondary,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Divider(height: 30, color: tokens.border.divider),
                            Text(
                              s.serviceSchedule,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        );
                      }
                      if (visible.isEmpty) {
                        return DcoEmptyState(
                          title: s.maintenanceNothingScheduled,
                          body: access.canManagePlan
                              ? s.maintenancePlanEmptyBody
                              : s.maintenanceNothingDue,
                          actionLabel: s.dashboardAddPlanItem,
                          onAction: access.canManagePlan
                              ? () => context.push(AppRoutes.maintenancePlan)
                              : null,
                        );
                      }
                      final i = index - 1;
                      final item = visible[i];
                      return ServiceTimelineRow(
                        key: ValueKey(item.id),
                        item: item,
                        now: now,
                        mileage: vehicle.mileage,
                        unit: lengthUnit,
                        urgency: urgency(item),
                        first: i == 0,
                        last: i == visible.length - 1,
                        onTap: access.canCreate
                            ? () => context.push(
                                AppRoutes.maintenanceRegisterItem(item.id),
                              )
                            : null,
                      );
                    },
                  ),
                  if (access.canCreate)
                    Positioned(
                      right: space,
                      bottom: 70,
                      child: FloatingActionButton.extended(
                        backgroundColor: tokens.button.primary.background,
                        foregroundColor: tokens.text.onAccent,
                        heroTag: 'btn-add-maintenance',
                        onPressed: () =>
                            context.push(AppRoutes.maintenanceRegister),
                        label: Text(s.dashboardLogService),
                        icon: const Icon(Icons.car_repair),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            tokens.radius.full,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
