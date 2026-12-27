import 'dart:convert';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/sync/outbox_models.dart';
import 'package:dco_mobile/core/theme/dco_layout.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/units/money_format.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class PendingChangesScreen extends ConsumerWidget {
  const PendingChangesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(s.syncPendingItems)),
      body: SafeArea(
        child: ref
            .watch(pendingChangesProvider)
            .when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.syncPendingLoadError),
                    TextButton(
                      onPressed: () => ref.invalidate(pendingChangesProvider),
                      child: Text(s.retry),
                    ),
                  ],
                ),
              ),
              data: (rows) {
                if (rows.isEmpty) {
                  return Center(child: Text(s.syncNoPendingItems));
                }
                final vehicles = {
                  for (final v
                      in ref.watch(garageVehiclesProvider).asData?.value ??
                          const <Vehicle>[])
                    v.id: v.licensePlate.isEmpty
                        ? v.yearMakeModel
                        : v.licensePlate,
                };
                final unit = ref.watch(lengthUnitProvider);
                final time = DateFormat.yMMMd(s.localeName).add_jm();
                final groups = <(String, IconData), List<OutboxEntry>>{};
                for (final row
                    in rows.toList()..sort((a, b) => b.id.compareTo(a.id))) {
                  (groups[_group(row.entityType, s)] ??= []).add(row);
                }
                final style = Theme.of(context).textTheme;
                final tokens = context.tokens;
                return CustomScrollView(
                  slivers: [
                    for (final group in groups.entries) ...[
                      SliverToBoxAdapter(
                        child: Semantics(
                          header: true,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                            child: Row(
                              children: [
                                Icon(
                                  group.key.$2,
                                  color: tokens.icon.active,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    group.key.$1,
                                    style: style.titleMedium,
                                  ),
                                ),
                                Text(
                                  '${group.value.length}',
                                  style: style.titleMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SliverList.separated(
                        itemCount: group.value.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 1,
                          indent: 48,
                          endIndent: 16,
                          color: tokens.border.divider,
                        ),
                        itemBuilder: (context, index) => _ChangeRow(
                          row: group.value[index],
                          vehicles: vehicles,
                          unit: unit,
                          time: time,
                        ),
                      ),
                    ],
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],
                );
              },
            ),
      ),
    );
  }
}

class _ChangeRow extends StatelessWidget {
  const _ChangeRow({
    required this.row,
    required this.vehicles,
    required this.unit,
    required this.time,
  });

  final OutboxEntry row;
  final Map<String, String> vehicles;
  final MileageUnit unit;
  final DateFormat time;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final style = Theme.of(context).textTheme;
    final data = _fields(row.payload);
    final vehicle =
        vehicles[row.entityType == OutboxEntityType.vehicle
            ? row.entityId
            : data['vehicle_id']];
    final operation = switch (row.op) {
      'delete' => s.delete,
      'archive' => s.vehicleArchiveAction,
      'upsert' => s.save,
      _ => s.syncOther,
    };
    final mileage = data['mileage'] ?? data['odometer'];
    final amount = switch (row.entityType) {
      OutboxEntityType.expense => data['amount'],
      OutboxEntityType.serviceRecord when data['is_reading'] != true =>
        data['total_cost'],
      OutboxEntityType.fuelLog => data['cost'],
      _ => null,
    };
    final currency = data['currency'];
    final title =
        _label(row, data, s) ??
        '${s.syncRecord} #${row.entityId.characters.take(8)}';
    return Padding(
      key: ValueKey(row.id),
      padding: const EdgeInsets.fromLTRB(48, 12, DcoLayout.screenPadding, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              title,
              if (amount is num &&
                  amount.isFinite &&
                  currency is String &&
                  currency.length == 3)
                MoneyFormat.labeled(amount.toDouble(), currency)
              else if (mileage is num && mileage.isFinite)
                MileageFormat.labeled(mileage.toDouble(), unit),
            ].join(' · '),
            style: style.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            [
              if (vehicle != null && vehicle != title) vehicle,
              operation,
              time.format(row.clientTs.toLocal()),
            ].join(' · '),
            style: style.bodySmall,
          ),
        ],
      ),
    );
  }
}

(String, IconData) _group(String type, AppLocalizations s) => switch (type) {
  OutboxEntityType.vehicle => (s.syncVehicles, Icons.directions_car_outlined),
  OutboxEntityType.serviceRecord => (
    s.syncServiceRecords,
    Icons.build_outlined,
  ),
  OutboxEntityType.planItem => (s.maintenancePlanTitle, Icons.event_outlined),
  OutboxEntityType.expense => (s.syncExpenses, Icons.receipt_long_outlined),
  OutboxEntityType.fuelLog => (
    s.syncFuelLogs,
    Icons.local_gas_station_outlined,
  ),
  OutboxEntityType.fuelType => (s.fuelTypesTitle, Icons.local_offer_outlined),
  OutboxEntityType.part => (s.syncParts, Icons.settings_outlined),
  OutboxEntityType.document => (s.syncDocuments, Icons.folder_outlined),
  OutboxEntityType.trip => (s.tripLogTitle, Icons.signpost_outlined),
  OutboxEntityType.routeEvent => (s.routesTitle, Icons.route_outlined),
  OutboxEntityType.notification => (
    s.notificationsTitle,
    Icons.notifications_outlined,
  ),
  OutboxEntityType.media => (s.syncMedia, Icons.image_outlined),
  OutboxEntityType.user => (s.profileTitle, Icons.person_outline),
  OutboxEntityType.vehicleShare => (
    s.drawerShareVehicles,
    Icons.share_outlined,
  ),
  OutboxEntityType.warranty => (
    s.vehicleDetailWarranty,
    Icons.verified_outlined,
  ),
  OutboxEntityType.handoverReceipt => (
    s.handoverReceiptTitle,
    Icons.fact_check_outlined,
  ),
  _ => (s.syncOther, Icons.sync),
};

Map<String, dynamic> _fields(String payload) {
  try {
    final fields = jsonDecode(payload);
    if (fields is Map<String, dynamic>) return fields;
  } on FormatException {
    // Older or unreadable changes still count and can be identified by ID.
  }
  return const {};
}

String? _label(OutboxEntry row, Map<String, dynamic> data, AppLocalizations s) {
  String? field(String key) {
    final value = data[key];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  return switch (row.entityType) {
    OutboxEntityType.vehicle =>
      field('nickname') ??
          field('name') ??
          field('license_plate') ??
          (data['mileage'] is num ? s.odometerReadingTitle : null),
    OutboxEntityType.serviceRecord =>
      data['is_reading'] == true ? s.odometerReadingTitle : field('title'),
    OutboxEntityType.fuelLog =>
      field('fuel_type_name') ??
          (data['kind'] == 'charge' ? s.dashboardCharge : null),
    OutboxEntityType.expense =>
      field('notes')?.split('\n').first.characters.take(80).toString() ??
          switch (data['category']) {
            'fuel' => s.expenseCategoryFuel,
            'maintenance' => s.expenseCategoryMaintenance,
            'insurance' => s.expenseCategoryInsurance,
            'parking' => s.expenseCategoryParking,
            'tolls' => s.expenseCategoryTolls,
            'parts' => s.expenseCategoryParts,
            'other' => s.expenseCategoryOther,
            _ => null,
          },
    OutboxEntityType.trip => field('destination') ?? field('origin'),
    OutboxEntityType.document ||
    OutboxEntityType.part ||
    OutboxEntityType.fuelType ||
    OutboxEntityType.planItem => field('name'),
    OutboxEntityType.user => s.profileTitle,
    _ => null,
  };
}
