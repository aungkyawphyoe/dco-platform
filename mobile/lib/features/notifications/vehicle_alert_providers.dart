import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/storage/account_lifecycle.dart';
import '../expenses/domain/entities/expense.dart';
import '../fleet/providers.dart';
import '../fuel/domain/entities/fuel_log.dart';
import '../garage/domain/entities/vehicle.dart';
import '../garage/providers.dart';
import '../maintenance/providers.dart';
import '../settings/providers.dart';
import 'data/vehicle_alert_store.dart';
import 'domain/vehicle_alerts.dart';
import 'expiry_providers.dart';

final vehicleAlertStoreProvider = Provider<VehicleAlertStore?>((ref) {
  final user = ref.watch(currentUserIdProvider);
  if (user == null || ref.watch(accountTransitionProvider)) return null;
  ref.watch(accountEpochProvider);
  return VehicleAlertStore(ref.watch(appDatabaseProvider), user);
});

final vehicleAlertPhonePreferencesProvider =
    StreamProvider<Set<VehicleAlertKind>>((ref) {
      return ref.watch(vehicleAlertStoreProvider)?.watchPhonePreferences() ??
          Stream.value(const {});
    });

final _vehicleExpensesProvider = StreamProvider.autoDispose
    .family<List<Expense>, String>((ref, id) {
      return ref.watch(expenseRepositoryProvider).watchForVehicle(id);
    });

final _vehicleFuelProvider = StreamProvider.autoDispose
    .family<List<FuelLog>, ({String id, FuelLogKind kind})>((ref, key) {
      return ref
          .watch(fuelRepositoryProvider)
          .watchLogs(vehicleId: key.id, kind: key.kind);
    });

final vehicleAlertInputsProvider =
    Provider.autoDispose<List<VehicleAlertInput>?>((ref) {
      final user = ref.watch(currentUserIdProvider);
      if (user == null || ref.watch(accountTransitionProvider)) return const [];
      if (!ref.watch(appConfigProvider).mockAuth &&
          ref.watch(entitlementsProvider).valueOrNull == null) {
        return null;
      }
      if (ref.watch(driverOrganizationIdProvider) != null) return const [];

      final vehicles = ref.watch(garageVehiclesProvider).asData?.value;
      if (vehicles == null) return null;
      final result = <VehicleAlertInput>[];
      var ready = true;
      for (final vehicle in vehicles) {
        if (vehicle.userId != user ||
            vehicle.source != VehicleSource.owned ||
            vehicle.archived) {
          continue;
        }
        final expenses = ref
            .watch(_vehicleExpensesProvider(vehicle.id))
            .asData
            ?.value;
        final refuel = ref
            .watch(
              _vehicleFuelProvider((id: vehicle.id, kind: FuelLogKind.refuel)),
            )
            .asData
            ?.value;
        final charge = ref
            .watch(
              _vehicleFuelProvider((id: vehicle.id, kind: FuelLogKind.charge)),
            )
            .asData
            ?.value;
        final service = ref
            .watch(maintenanceHistoryForVehicleProvider(vehicle.id))
            .asData
            ?.value;
        final plans = ref
            .watch(maintenancePlanForVehicleProvider(vehicle.id))
            .asData
            ?.value;
        if (expenses == null ||
            refuel == null ||
            charge == null ||
            service == null ||
            plans == null) {
          ready = false;
          continue;
        }
        result.add((
          vehicle: vehicle,
          expenses: expenses,
          fuel: [...refuel, ...charge],
          service: service,
          plans: plans,
        ));
      }
      return ready ? result : null;
    });

final vehicleAlertCandidatesProvider =
    Provider.autoDispose<List<VehicleAlert>?>((ref) {
      final inputs = ref.watch(vehicleAlertInputsProvider);
      ref.watch(notificationDayProvider);
      final time = ref.watch(reminderTimeProvider).asData?.value;
      if (inputs == null || time == null) return null;
      final now = DateTime.now();
      final alerts = VehicleAlertPlan(inputs, now, time: time).alerts();
      DateTime? next;
      for (final alert in alerts) {
        final at = alert.fireAt;
        if (at.isAfter(now) && (next == null || at.isBefore(next))) {
          next = at;
        }
      }
      if (next != null) {
        final timer = Timer(next.difference(now), ref.invalidateSelf);
        ref.onDispose(timer.cancel);
      }
      return alerts;
    });

final _vehicleAlertEventsProvider = StreamProvider<List<VehicleAlertEvent>>((
  ref,
) {
  return ref.watch(vehicleAlertStoreProvider)?.watchEvents() ??
      Stream.value(const []);
});

final vehicleAlertEventsProvider =
    Provider.autoDispose<List<VehicleAlertEvent>>((ref) {
      final inputs = ref.watch(vehicleAlertInputsProvider);
      if (inputs == null || inputs.isEmpty) return const [];
      final owned = inputs.map((input) => input.vehicle.id).toSet();
      final events = ref.watch(_vehicleAlertEventsProvider).asData?.value ?? [];
      return events
          .where(
            (event) =>
                event.alert.vehicleId == null ||
                owned.contains(event.alert.vehicleId),
          )
          .toList();
    });
