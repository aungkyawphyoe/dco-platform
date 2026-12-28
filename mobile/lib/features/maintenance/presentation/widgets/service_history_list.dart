import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/units/money_format.dart';
import 'package:dco_mobile/core/widgets/dco_empty_state.dart';
import 'package:dco_mobile/core/widgets/history_timeline.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/service_record.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The maintenance history list for one vehicle, shared by the standalone
/// Service History screen and the vehicle detail Maintenance tab.
class ServiceHistoryList extends ConsumerWidget {
  const ServiceHistoryList({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final history = ref.watch(maintenanceHistoryForVehicleProvider(vehicleId));
    final lengthUnit = ref.watch(lengthUnitProvider);

    return history.when(
      loading: () =>
          Center(child: CircularProgressIndicator(color: tokens.text.accent)),
      error: (error, _) =>
          DcoEmptyState(title: s.serviceHistoryLoadError, body: '$error'),
      data: (records) {
        if (records.isEmpty) {
          return DcoEmptyState(
            title: s.serviceHistoryEmptyTitle,
            body: s.serviceHistoryEmptyBody,
          );
        }
        return HistoryTimeline<ServiceRecord>(
          items: records,
          dateOf: (record) => record.servicedOn,
          entryOf: (record) {
            final reading = record.isReading;
            final mileage = record.odometer == null
                ? '—'
                : MileageFormat.labeled(record.odometer!, lengthUnit);
            final workshop = record.workshopName?.trim();
            final details = [
              if (record.odometer != null) mileage,
              if (workshop != null && workshop.isNotEmpty) workshop,
            ];
            return (
              title: reading ? s.odometerReadingTitle : record.title,
              caption: reading
                  ? s.activityMileage
                  : details.isEmpty
                  ? s.serviceDetailTitle
                  : details.join('  ·  '),
              value: reading
                  ? mileage
                  : MoneyFormat.labeled(record.totalCost, record.currency),
              route: AppRoutes.serviceDetail(record.id),
              icon: reading ? Icons.speed_outlined : Icons.build_outlined,
              color: tokens.chart.maintenance,
            );
          },
        );
      },
    );
  }
}
