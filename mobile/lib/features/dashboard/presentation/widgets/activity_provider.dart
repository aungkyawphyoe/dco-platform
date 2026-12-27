import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/units/money_format.dart';
import 'package:dco_mobile/features/expenses/domain/entities/expense.dart';
import 'package:dco_mobile/features/expenses/providers.dart';
import 'package:dco_mobile/features/fuel/providers.dart';
import 'package:dco_mobile/features/fuel/domain/entities/fuel_log.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ActivityRole { service, fuel, expense }

typedef Activity = ({
  DateTime date,
  DateTime created,
  String title,
  String value,
  String route,
  IconData icon,
  String category,
  ActivityRole role,
});

final activityProvider = Provider.autoDispose
    .family<AsyncValue<List<Activity>>, AppLocalizations>((ref, s) {
      final services = ref.watch(maintenanceHistoryProvider);
      final fuel = ref.watch(vehicleFuelLogsProvider);
      final expenses = ref.watch(vehicleExpensesProvider);
      final lengthUnit = ref.watch(lengthUnitProvider);
      for (final source in [services, fuel, expenses]) {
        if (source.hasError) {
          return AsyncError(source.error!, source.stackTrace!);
        }
      }
      if (services.isLoading || fuel.isLoading || expenses.isLoading) {
        return const AsyncLoading();
      }
      // Auto-created expenses share their source service/refuel record ID.
      final sourceRecordIds = {
        for (final record in services.requireValue) record.id,
        for (final record in fuel.requireValue) record.id,
      };
      final activities =
          <Activity>[
            for (final record in services.requireValue)
              (
                date: record.servicedOn,
                created: record.createdAt,
                title: record.isReading ? s.odometerReadingTitle : record.title,
                value: record.isReading
                    ? record.odometer == null
                          ? '—'
                          : MileageFormat.labeled(record.odometer!, lengthUnit)
                    : MoneyFormat.labeled(record.totalCost, record.currency),
                route: AppRoutes.serviceDetail(record.id),
                icon: record.isReading
                    ? Icons.speed_outlined
                    : Icons.build_outlined,
                category: record.isReading
                    ? s.activityMileage
                    : s.serviceDetailTitle,
                role: ActivityRole.service,
              ),
            for (final record in fuel.requireValue)
              (
                date: record.loggedOn,
                created: record.createdAt,
                title: record.fillStatus == 'full'
                    ? '${s.fuelFillFull} - ${record.fuelTypeName}'
                    : record.fuelTypeName,
                value: MoneyFormat.labeled(record.cost, record.currency),
                route: AppRoutes.fuelLogDetail(record.id),
                icon: record.kind == FuelLogKind.charge
                    ? Icons.bolt_outlined
                    : Icons.local_gas_station_outlined,
                category: record.kind == FuelLogKind.charge
                    ? s.dashboardCharge
                    : s.expenseCategoryFuel,
                role: ActivityRole.fuel,
              ),
            for (final record in expenses.requireValue.where(
              (record) => !sourceRecordIds.contains(record.id),
            ))
              (
                date: record.incurredOn,
                created: record.createdAt,
                title:
                    record.notesPreview ??
                    switch (record.category) {
                      ExpenseCategory.fuel => s.expenseCategoryFuel,
                      ExpenseCategory.maintenance =>
                        s.expenseCategoryMaintenance,
                      ExpenseCategory.insurance => s.expenseCategoryInsurance,
                      ExpenseCategory.parking => s.expenseCategoryParking,
                      ExpenseCategory.tolls => s.expenseCategoryTolls,
                      ExpenseCategory.parts => s.expenseCategoryParts,
                      ExpenseCategory.other => s.expenseCategoryOther,
                    },
                value: MoneyFormat.labeled(record.amount, record.currency),
                route: AppRoutes.expenseDetail(record.id),
                icon: Icons.receipt_long_outlined,
                category: s.activityExpense,
                role: ActivityRole.expense,
              ),
          ]..sort((a, b) {
            final byDate = b.date.compareTo(a.date);
            if (byDate != 0) return byDate;
            final byCreation = b.created.compareTo(a.created);
            return byCreation != 0 ? byCreation : a.route.compareTo(b.route);
          });

      return AsyncData(activities);
    });

void retryActivity(WidgetRef ref) {
  ref.invalidate(maintenanceHistoryProvider);
  ref.invalidate(vehicleFuelLogsProvider);
  ref.invalidate(vehicleExpensesProvider);
}
