import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../generated/app_localizations.dart';
import '../garage/domain/entities/vehicle.dart';
import '../fuel/providers.dart';
import '../fuel/domain/entities/fuel_log.dart';
import '../stats/domain/fuel_stats_calculator.dart';
import '../stats/domain/stats_period.dart';

final _tripFuelLogs = StreamProvider.autoDispose.family<List<FuelLog>, Vehicle>(
  (ref, vehicle) => ref
      .watch(fuelRepositoryProvider)
      .watchLogs(vehicleId: vehicle.id, kind: fuelLogKindFor(vehicle)),
);

class TripCost extends ConsumerWidget {
  const TripCost({
    super.key,
    required this.vehicle,
    required this.end,
    required this.distance,
    required this.unit,
  });
  final Vehicle vehicle;
  final DateTime end;
  final double? distance;
  final String unit;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final through = DateTime(end.year, end.month, end.day + 1);
    final logs =
        ref
            .watch(_tripFuelLogs(vehicle))
            .valueOrNull
            ?.where((log) => log.loggedOn.isBefore(through))
            .toList() ??
        [];
    final currencies = logs.map((log) => log.currency).toSet();
    String amount = strings.tripEstimateUnavailable;
    String? perUnit;
    if (currencies.length == 1) {
      final stats = FuelStats.compute(
        logs: logs,
        period: StatsPeriod.all,
        lengthUnit: MileageUnit.km,
        mode: fuelLogKindFor(vehicle) == FuelLogKind.charge
            ? FuelStatsMode.charge
            : FuelStatsMode.refuel,
      );
      final rate = stats.costPer100;
      if (stats.consumption != null && rate != null) {
        final unitRate =
            rate / 100 * (unit == 'mi' ? MileageUnit.kmPerMile : 1);
        perUnit = '${currencies.single} ${unitRate.toStringAsFixed(2)}/$unit';
        if (distance != null) {
          amount =
              '${currencies.single} ${(distance! * unitRate).toStringAsFixed(2)}';
        }
      }
    }
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        strings.tripOdometerDistance(
          '${distance?.toStringAsFixed(1) ?? '—'} $unit',
        ),
      ),
      subtitle: Text(
        ['${strings.tripEnergyCost}: $amount', ?perUnit].join(' · '),
      ),
    );
  }
}
