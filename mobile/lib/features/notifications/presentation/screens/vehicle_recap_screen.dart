import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/dco_tokens.dart';
import '../../../../core/units/mileage_format.dart';
import '../../../../core/widgets/dco_card.dart';
import '../../../../generated/app_localizations.dart';
import '../../../settings/providers.dart';
import '../../domain/vehicle_alerts.dart';
import '../../vehicle_alert_providers.dart';

class VehicleRecapScreen extends ConsumerWidget {
  const VehicleRecapScreen({super.key, this.month});

  final String? month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final inputs = ref.watch(vehicleAlertInputsProvider);
    final unit = ref.watch(lengthUnitProvider);
    final today = DateTime.now();
    final period = DateTime.tryParse('$month-01');
    final monthLabel = period == null
        ? null
        : DateFormat.yMMMM(s.localeName).format(period);
    final vehicles =
        period == null ||
            inputs == null ||
            !period.isBefore(DateTime(today.year, today.month))
        ? <RecapVehicle>[]
        : VehicleAlertPlan(inputs, today).recap(period);

    return Scaffold(
      appBar: AppBar(title: Text(s.vehicleRecapTitle)),
      body: inputs == null
          ? const Center(child: CircularProgressIndicator())
          : vehicles.isEmpty
          ? Center(child: Text(s.vehicleRecapEmpty))
          : ListView(
              padding: EdgeInsets.all(tokens.space.s4),
              children: [
                if (monthLabel != null)
                  Text(
                    monthLabel,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                for (final recap in vehicles)
                  Padding(
                    padding: EdgeInsets.only(top: tokens.space.s3),
                    child: DcoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recap.vehicle.displayName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (recap.spending.isNotEmpty) ...[
                            SizedBox(height: tokens.space.s3),
                            Text(s.vehicleRecapSpent),
                            for (final amount in recap.spending.entries)
                              Text(
                                NumberFormat.currency(
                                    locale: s.localeName,
                                    name: amount.key,
                                    symbol: '${amount.key} ',
                                  ).format(amount.value),
                              ),
                          ],
                          if (recap.reading case final reading?) ...[
                            SizedBox(height: tokens.space.s3),
                            Text(s.vehicleRecapReading),
                            Text(
                              '${MileageFormat.labeled(reading.miles, unit)} · ${DateFormat.yMMMd(s.localeName).format(reading.on)}',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
